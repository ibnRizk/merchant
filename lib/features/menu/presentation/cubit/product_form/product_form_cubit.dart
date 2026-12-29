import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure_message.dart';
import '../../../../../core/error/failures.dart';
import '../../../domain/entities/catalog_metadata.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/params/offer_draft.dart';
import '../../../domain/params/product_params.dart';
import '../../../domain/repos/catalog_repository.dart';
import 'product_form_state.dart';

export 'product_form_state.dart';

/// Add/edit product. Loads the catalog metadata first (the API needs a
/// valid `category_id`), plus the full product when editing.
class ProductFormCubit extends Cubit<ProductFormState> {
  final CatalogRepository _repository;
  final DateTime Function() _now;
  int? _productId;

  ProductFormCubit({
    required CatalogRepository repository,
    DateTime Function() now = DateTime.now,
  }) : _repository = repository,
       _now = now,
       super(const ProductFormLoading());

  /// [productId] is `null` when adding a product.
  Future<void> load({int? productId}) async {
    _productId = productId;
    emit(const ProductFormLoading());

    // Both requests run in parallel.
    final Future<Either<Failure, CatalogMetadata>> metadataRequest =
        _repository.getMetadata();
    final Future<Either<Failure, Product>>? productRequest = productId == null
        ? null
        : _repository.getProduct(productId);
    final Either<Failure, CatalogMetadata> metadata = await metadataRequest;
    final Either<Failure, Product>? product = await productRequest;
    if (isClosed) return;

    emit(
      metadata.fold(
        (failure) => ProductFormLoadFailure(failure.displayMessage),
        (metadata) => product == null
            ? ProductFormEditing(metadata, null)
            : product.fold(
                (failure) => ProductFormLoadFailure(failure.displayMessage),
                (product) => ProductFormEditing(metadata, product),
              ),
      ),
    );
  }

  Future<void> retry() => load(productId: _productId);

  /// Creates or updates the product, then applies [isAvailable] through the
  /// status endpoint, which is the only way the API changes availability,
  /// and last [offer] through its own. `null` leaves the offer as it is (see
  /// [deleteOffer]).
  Future<void> save(
    ProductDraft draft, {
    required bool isAvailable,
    OfferDraft? offer,
  }) async {
    final ProductFormState current = state;
    if (current is! ProductFormReady || current is ProductFormSaving) return;

    final Product? existing = current.product;
    // An untouched offer isn't sent again: one that ended would be refused
    // and block every other edit.
    final OfferDraft? newOffer = offer == null || offer.matches(existing?.offer)
        ? null
        : offer;
    final OfferError? offerError = newOffer?.validationError(
      price: draft.price,
      now: _now(),
    );
    if (offerError != null) {
      emit(ProductFormOfferInvalid(current.metadata, existing, offerError));
      return;
    }

    if (existing == null) {
      await _create(current.metadata, draft, isAvailable, newOffer);
    } else {
      await _update(current.metadata, existing, draft, isAvailable, newOffer);
    }
  }

  /// Removes the saved offer right away, keeping the form open.
  Future<void> deleteOffer() async {
    final ProductFormState current = state;
    if (current is! ProductFormReady || current is ProductFormSaving) return;
    final Product? existing = current.product;
    if (existing == null || existing.offer == null) return;

    emit(ProductFormSaving(current.metadata, existing));
    final result = await _repository.deleteOffer(existing.id);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => ProductFormSaveFailure(
          current.metadata,
          existing,
          failure.displayMessage,
        ),
        (product) => ProductFormOfferDeleted(current.metadata, product),
      ),
    );
  }

  Future<void> _create(
    CatalogMetadata metadata,
    ProductDraft draft,
    bool isAvailable,
    OfferDraft? offer,
  ) async {
    emit(ProductFormSaving(metadata, null));
    final result = await _repository.createProduct(draft);
    if (isClosed) return;

    final Product? created = result.fold((_) => null, (p) => p);
    if (created == null) {
      emit(
        ProductFormSaveFailure(metadata, null, _messageOf(result)),
      );
      return;
    }
    // New products go live immediately; hide it if the merchant said so.
    if (isAvailable == created.isActive) {
      await _finish(metadata, created, offer);
      return;
    }
    await _applyStatus(metadata, created, isAvailable, offer);
  }

  Future<void> _update(
    CatalogMetadata metadata,
    Product existing,
    ProductDraft draft,
    bool isAvailable,
    OfferDraft? offer,
  ) async {
    final ProductUpdate update = ProductUpdate.changesFrom(existing, draft);
    final bool statusChanged = isAvailable != existing.isActive;
    if (update.isEmpty && !statusChanged && offer == null) {
      emit(ProductFormUnchanged(metadata, existing));
      return;
    }

    emit(ProductFormSaving(metadata, existing));
    Product saved = existing;
    if (!update.isEmpty) {
      final result = await _repository.updateProduct(existing.id, update);
      if (isClosed) return;
      final Product? updated = result.fold((_) => null, (p) => p);
      if (updated == null) {
        emit(ProductFormSaveFailure(metadata, existing, _messageOf(result)));
        return;
      }
      saved = updated;
    }

    if (!statusChanged) {
      await _finish(metadata, saved, offer);
      return;
    }
    if (update.isEmpty) {
      // Nothing is saved yet, so its failure is the save's.
      final result = await _repository.updateStatus(
        existing.id,
        isActive: isAvailable,
      );
      if (isClosed) return;
      if (result.isLeft()) {
        emit(ProductFormSaveFailure(metadata, existing, _messageOf(result)));
        return;
      }
      await _finish(metadata, existing.copyWith(isActive: isAvailable), offer);
      return;
    }
    await _applyStatus(metadata, saved, isAvailable, offer);
  }

  /// Runs after the product itself is saved; a failure here is reported as
  /// a partial save rather than losing the saved details.
  Future<void> _applyStatus(
    CatalogMetadata metadata,
    Product saved,
    bool isAvailable,
    OfferDraft? offer,
  ) async {
    final result = await _repository.updateStatus(
      saved.id,
      isActive: isAvailable,
    );
    if (isClosed) return;
    await _finish(
      metadata,
      result.isRight() ? saved.copyWith(isActive: isAvailable) : saved,
      offer,
      statusUpdateFailed: result.isLeft(),
    );
  }

  /// The last step of every save: the offer, after the price it depends on.
  Future<void> _finish(
    CatalogMetadata metadata,
    Product saved,
    OfferDraft? offer, {
    bool statusUpdateFailed = false,
  }) async {
    Product latest = saved;
    if (offer != null) {
      final result = await _repository.saveOffer(saved.id, offer);
      if (isClosed) return;
      final Product? updated = result.fold((_) => null, (p) => p);
      if (updated == null) {
        emit(ProductFormOfferFailure(metadata, saved, _messageOf(result)));
        return;
      }
      latest = updated;
    }
    emit(
      ProductFormSaved(
        metadata,
        latest,
        statusUpdateFailed: statusUpdateFailed,
      ),
    );
  }

  static String _messageOf<T>(Either<Failure, T> result) =>
      result.fold((failure) => failure.displayMessage, (_) => '');
}
