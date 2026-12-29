import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/features/menu/domain/entities/product.dart';
import 'package:ssm_merchant/features/menu/domain/entities/product_offer.dart';
import 'package:ssm_merchant/features/menu/domain/params/offer_draft.dart';
import 'package:ssm_merchant/features/menu/domain/params/product_params.dart';
import 'package:ssm_merchant/features/menu/presentation/cubit/product_form/product_form_cubit.dart';

import '../menu_fakes.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 28, 12);
  final DateTime yesterday = now.subtract(const Duration(days: 1));
  const OfferDraft newOffer = OfferDraft(
    discount: 20,
    type: OfferDiscountType.percent,
  );
  const Left<Failure, Product> refused = Left<Failure, Product>(
    ServerFailure(message: 'refused'),
  );

  /// #1, with an offer that has ended.
  final Product existing = Product(
    id: 1,
    name: 'Product 1',
    description: 'Description 1',
    price: 28,
    isActive: true,
    category: burgers,
    offer: ProductOffer(
      discount: 10,
      type: OfferDiscountType.percent,
      endsAt: yesterday,
      status: OfferStatus.expired,
    ),
  );
  final OfferDraft untouched = OfferDraft(
    discount: 10,
    type: OfferDiscountType.percent,
    endsAt: yesterday,
  );

  late FakeCatalogRepository repository;
  late ProductFormCubit cubit;

  ProductDraft draft({double price = 28}) => ProductDraft(
    name: existing.name,
    description: existing.description,
    price: price,
    categoryId: burgers.id,
  );

  setUp(() async {
    repository = FakeCatalogRepository()..productResult = Right(existing);
    cubit = ProductFormCubit(repository: repository, now: () => now);
    await cubit.load(productId: 1);
  });

  tearDown(() => cubit.close());

  test('saves a changed offer on its own', () async {
    await cubit.save(draft(), isAvailable: true, offer: newOffer);

    expect(repository.offerSaves.single, (id: 1, offer: newOffer));
    expect(repository.updates, isEmpty);
    expect(cubit.state, isA<ProductFormSaved>());
  });

  test('adds the offer to a product just created', () async {
    await cubit.load();

    await cubit.save(draft(), isAvailable: true, offer: newOffer);

    expect(repository.offerSaves.single.id, 9);
  });

  test('an ended offer left as it was does not block other edits', () async {
    await cubit.save(draft(price: 30), isAvailable: true, offer: untouched);

    expect(repository.offerSaves, isEmpty);
    expect(cubit.state, isA<ProductFormSaved>());
  });

  test('nothing changed when the offer is untouched', () async {
    await cubit.save(draft(), isAvailable: true, offer: untouched);

    expect(cubit.state, isA<ProductFormUnchanged>());
  });

  test('an invalid offer sends nothing', () async {
    await cubit.save(
      draft(price: 30),
      isAvailable: true,
      offer: const OfferDraft(discount: 100, type: OfferDiscountType.percent),
    );

    expect(
      (cubit.state as ProductFormOfferInvalid).error,
      OfferError.percentTooHigh,
    );
    expect(repository.updates, isEmpty);
  });

  test('an amount is checked against the price being saved', () async {
    await cubit.save(
      draft(price: 15),
      isAvailable: true,
      offer: const OfferDraft(discount: 20, type: OfferDiscountType.amount),
    );

    expect(cubit.state, isA<ProductFormOfferInvalid>());
  });

  test('a refused offer keeps the details that were saved', () async {
    repository.offerResult = refused;

    await cubit.save(draft(price: 30), isAvailable: true, offer: newOffer);

    final ProductFormOfferFailure state =
        cubit.state as ProductFormOfferFailure;
    expect(state.message, 'refused');
    expect(state.product!.price, 30);
  });

  test('retrying after a refused offer sends only the offer', () async {
    repository
      ..updateResult = Right(product(1, price: 30))
      ..offerResult = refused;
    await cubit.save(draft(price: 30), isAvailable: true, offer: newOffer);
    repository.offerResult = Right(product(1));

    await cubit.save(draft(price: 30), isAvailable: true, offer: newOffer);

    expect(repository.updates, hasLength(1));
    expect(repository.offerSaves, hasLength(2));
    expect(cubit.state, isA<ProductFormSaved>());
  });

  test('deleteOffer removes it and stays on the form', () async {
    await cubit.deleteOffer();

    expect(repository.offerDeletes, <int>[1]);
    expect((cubit.state as ProductFormOfferDeleted).product!.offer, isNull);
  });

  test('a failed delete keeps the offer', () async {
    repository.deleteOfferResult = refused;

    await cubit.deleteOffer();

    expect((cubit.state as ProductFormSaveFailure).product!.offer, isNotNull);
  });
}
