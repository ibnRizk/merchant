import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure_message.dart';
import '../../../../../core/error/failures.dart';
import '../../../domain/entities/pharmacy_request.dart';
import '../../../domain/repos/pharmacy_repository.dart';
import 'pharmacy_request_state.dart';

export 'pharmacy_request_state.dart';

/// One request: its details, prescription image, the price quote
/// (`POST .../quote`) and the rejection (`POST .../reject`).
class PharmacyRequestCubit extends Cubit<PharmacyRequestState> {
  final PharmacyRepository _repository;
  int? _requestId;
  int _generation = 0;

  PharmacyRequestCubit({required PharmacyRepository repository})
    : _repository = repository,
      super(const PharmacyRequestLoading());

  Future<void> load(int requestId) async {
    _requestId = requestId;
    final int generation = ++_generation;
    emit(const PharmacyRequestLoading());
    final result = await _repository.getRequest(requestId);
    if (isClosed || generation != _generation) return;

    result.fold(
      (failure) => emit(PharmacyRequestLoadFailure(failure.displayMessage)),
      (PharmacyRequest request) {
        emit(PharmacyRequestLoaded(request: request));
        if (request.hasPrescription) loadPrescription();
      },
    );
  }

  /// Also the "retry" for a failed image.
  Future<void> loadPrescription() async {
    final PharmacyRequestState current = state;
    if (current is! PharmacyRequestLoaded ||
        current.prescriptionStatus == PrescriptionStatus.loading) {
      return;
    }
    emit(current.copyWith(prescriptionStatus: PrescriptionStatus.loading));
    final result = await _repository.getPrescription(current.request.id);
    final PharmacyRequestState latest = state;
    if (isClosed || latest is! PharmacyRequestLoaded) return;

    emit(
      result.fold(
        (_) => latest.copyWith(prescriptionStatus: PrescriptionStatus.failed),
        (Uint8List bytes) => latest.copyWith(
          prescriptionStatus: PrescriptionStatus.loaded,
          prescription: bytes,
        ),
      ),
    );
  }

  /// Validates [quote], then sends it. A request that moved on is
  /// announced and reloaded.
  Future<void> sendQuote(PharmacyQuote quote) async {
    final PharmacyRequestState current = state;
    if (current is! PharmacyRequestLoaded ||
        current.isSending ||
        !current.request.status.canQuote) {
      return;
    }
    final PharmacyQuoteError? error = quote.validationError;
    if (error != null) {
      emit(current.copyWith(notice: QuoteInvalidNotice(error)));
      return;
    }

    await _command(
      current,
      () => _repository.sendQuote(current.request, quote),
      QuoteSentNotice.new,
    );
  }

  /// Declines the request (`POST .../reject`) with [reason], the readable
  /// text the customer may see. A request that moved on is announced and
  /// reloaded; an empty reason is never sent.
  Future<void> reject({required String reason}) async {
    final PharmacyRequestState current = state;
    if (current is! PharmacyRequestLoaded ||
        current.isSending ||
        !current.request.status.canReject ||
        reason.trim().isEmpty) {
      return;
    }
    await _command(
      current,
      () => _repository.reject(current.request, reason: reason),
      RequestRejectedNotice.new,
    );
  }

  /// Refetches the request, keeping the image already loaded and what is on
  /// screen when it fails. For pull-to-refresh and live updates; a load
  /// that never succeeded is retried in full.
  Future<void> refresh() async {
    final int? requestId = _requestId;
    if (requestId == null) return;
    final PharmacyRequestState current = state;
    if (current is! PharmacyRequestLoaded) return load(requestId);
    // An answer to a command in flight would be overwritten by an older
    // read; it reloads afterwards if needed.
    if (current.isSending) return;

    final int generation = ++_generation;
    final result = await _repository.getRequest(requestId);
    final PharmacyRequestState latest = state;
    if (isClosed ||
        generation != _generation ||
        latest is! PharmacyRequestLoaded ||
        latest.isSending) {
      return;
    }
    result.fold(
      (_) {},
      (PharmacyRequest request) => emit(latest.copyWith(request: request)),
    );
  }

  /// Runs a quote or a rejection with the request marked as sending.
  Future<void> _command(
    PharmacyRequestLoaded current,
    Future<Either<Failure, PharmacyRequest>> Function() send,
    PharmacyNotice Function() onSuccess,
  ) async {
    // Any read in flight started before this command and is now stale.
    ++_generation;
    emit(current.copyWith(isSending: true));
    final Either<Failure, PharmacyRequest> result = await send();
    final PharmacyRequestState latest = state;
    if (isClosed || latest is! PharmacyRequestLoaded) return;

    result.fold(
      (Failure failure) {
        if (failure is ConflictFailure) {
          emit(
            latest.copyWith(
              isSending: false,
              notice: RequestNotActionableNotice(),
            ),
          );
          refresh();
        } else {
          emit(
            latest.copyWith(
              isSending: false,
              notice: PharmacyFailureNotice(failure.displayMessage),
            ),
          );
        }
      },
      (PharmacyRequest updated) => emit(
        latest.copyWith(
          request: updated,
          isSending: false,
          notice: onSuccess(),
        ),
      ),
    );
  }
}
