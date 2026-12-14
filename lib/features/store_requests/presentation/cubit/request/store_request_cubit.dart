import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure_message.dart';
import '../../../../../core/error/failures.dart';
import '../../../domain/entities/store_request.dart';
import '../../../domain/repos/store_requests_repository.dart';
import 'store_request_state.dart';

export 'store_request_state.dart';

/// One store request: its details and photos, the price
/// (`POST .../price`) and the rejection (`POST .../reject`).
class StoreRequestCubit extends Cubit<StoreRequestState> {
  final StoreRequestsRepository _repository;
  int? _requestId;
  int _generation = 0;

  StoreRequestCubit({required StoreRequestsRepository repository})
    : _repository = repository,
      super(const StoreRequestLoading());

  Future<void> load(int requestId) async {
    _requestId = requestId;
    final int generation = ++_generation;
    emit(const StoreRequestLoading());
    final result = await _repository.getRequest(requestId);
    if (isClosed || generation != _generation) return;

    result.fold(
      (failure) => emit(StoreRequestLoadFailure(failure.displayMessage)),
      (StoreRequest request) {
        emit(StoreRequestLoaded(request: request));
        _loadMissingImages();
      },
    );
  }

  /// Fetches [image]; also the "retry" for a failed one.
  Future<void> loadImage(StoreRequestImage image) async {
    final StoreRequestState current = state;
    if (current is! StoreRequestLoaded ||
        current.imageOf(image)?.status == RequestImageStatus.loading) {
      return;
    }
    final int requestId = current.request.id;
    _setImage(image, RequestImageLoad.loading);
    final Either<Failure, Uint8List> result = await _repository.getImage(
      requestId,
      image,
    );
    final StoreRequestState latest = state;
    if (isClosed ||
        latest is! StoreRequestLoaded ||
        latest.request.id != requestId) {
      return;
    }
    _setImage(
      image,
      result.fold(
        (_) => RequestImageLoad.failed,
        (Uint8List bytes) =>
            RequestImageLoad(RequestImageStatus.loaded, bytes),
      ),
    );
  }

  /// Validates [quote], then sends it. A request that moved on is
  /// announced and reloaded.
  Future<void> sendQuote(StoreRequestQuote quote) async {
    final StoreRequestState current = state;
    if (current is! StoreRequestLoaded ||
        current.isSending ||
        !current.request.status.canQuote) {
      return;
    }
    final StoreQuoteError? error = quote.validationError;
    if (error != null) {
      emit(current.copyWith(notice: StoreQuoteInvalidNotice(error)));
      return;
    }

    await _command(
      current,
      () => _repository.sendQuote(current.request, quote),
      StoreQuoteSentNotice.new,
    );
  }

  /// Declines the request (`POST .../reject`); [reason] is optional and may
  /// reach the customer as is. A request that moved on is announced and
  /// reloaded.
  Future<void> reject({String reason = ''}) async {
    final StoreRequestState current = state;
    if (current is! StoreRequestLoaded ||
        current.isSending ||
        !current.request.status.canReject) {
      return;
    }
    await _command(
      current,
      () => _repository.reject(current.request, reason: reason),
      StoreRequestRejectedNotice.new,
    );
  }

  /// Refetches the request, keeping the photos already loaded and what is on
  /// screen when it fails. For pull-to-refresh and live updates; a load that
  /// never succeeded is retried in full.
  Future<void> refresh() async {
    final int? requestId = _requestId;
    if (requestId == null) return;
    final StoreRequestState current = state;
    if (current is! StoreRequestLoaded) return load(requestId);
    // An answer to a command in flight would be overwritten by an older
    // read; it reloads afterwards if needed.
    if (current.isSending) return;

    final int generation = ++_generation;
    final result = await _repository.getRequest(requestId);
    final StoreRequestState latest = state;
    if (isClosed ||
        generation != _generation ||
        latest is! StoreRequestLoaded ||
        latest.isSending) {
      return;
    }
    result.fold((_) {}, (StoreRequest request) {
      emit(latest.copyWith(request: request));
      _loadMissingImages();
    });
  }

  /// Starts every photo not loaded or loading yet (a refresh may list new
  /// ones). Failed ones wait for their retry.
  void _loadMissingImages() {
    final StoreRequestState current = state;
    if (current is! StoreRequestLoaded) return;
    for (final StoreRequestImage image in current.request.images) {
      if (current.imageOf(image) == null) loadImage(image);
    }
  }

  void _setImage(StoreRequestImage image, RequestImageLoad load) {
    final StoreRequestState current = state;
    if (current is! StoreRequestLoaded) return;
    emit(
      current.copyWith(
        images: <String, RequestImageLoad>{
          ...current.images,
          image.key: load,
        },
        notice: null,
      ),
    );
  }

  /// Runs a price or a rejection with the request marked as sending.
  Future<void> _command(
    StoreRequestLoaded current,
    Future<Either<Failure, StoreRequest>> Function() send,
    StoreRequestNotice Function() onSuccess,
  ) async {
    // Any read in flight started before this command and is now stale.
    ++_generation;
    emit(current.copyWith(isSending: true));
    final Either<Failure, StoreRequest> result = await send();
    final StoreRequestState latest = state;
    if (isClosed || latest is! StoreRequestLoaded) return;

    result.fold(
      (Failure failure) {
        if (failure is ConflictFailure) {
          emit(
            latest.copyWith(
              isSending: false,
              notice: StoreRequestNotActionableNotice(),
            ),
          );
          refresh();
        } else {
          emit(
            latest.copyWith(
              isSending: false,
              notice: StoreRequestFailureNotice(failure.displayMessage),
            ),
          );
        }
      },
      (StoreRequest updated) => emit(
        latest.copyWith(
          request: updated.keepingImagesOf(latest.request),
          isSending: false,
          notice: onSuccess(),
        ),
      ),
    );
  }
}
