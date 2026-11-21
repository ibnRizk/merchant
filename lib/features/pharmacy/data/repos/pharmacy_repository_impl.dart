import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../../../core/api/idempotent_sender.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/guard_failure.dart';
import '../../../../core/utils/idempotency_key.dart';
import '../../domain/entities/pharmacy_request.dart';
import '../../domain/repos/pharmacy_repository.dart';
import '../datasources/pharmacy_remote_data_source.dart';

class PharmacyRepositoryImpl implements PharmacyRepository {
  /// Requests shown on the list (the API pages them).
  static const int pageSize = 50;

  final PharmacyRemoteDataSource _remote;

  /// Requests are keyed by `(quote: id, quote)` or
  /// `(reject: id, reason)`; the resource is the request id.
  final IdempotentSender _sender;

  PharmacyRepositoryImpl({
    required PharmacyRemoteDataSource remote,
    String Function() newKey = generateIdempotencyKey,
  }) : _remote = remote,
       _sender = IdempotentSender(newKey: newKey);

  @override
  Future<Either<Failure, List<PharmacyRequest>>> getRequests() =>
      guardFailure(() => _remote.getRequests(limit: pageSize));

  @override
  Future<Either<Failure, PharmacyRequest>> getRequest(int id) =>
      guardFailure(() => _remote.getRequest(id));

  @override
  Future<Either<Failure, Uint8List>> getPrescription(int id) =>
      guardFailure(() => _remote.getPrescription(id));

  /// The quote response may only carry `{status: quoted}`; the request is
  /// then updated locally with the quote that was sent.
  @override
  Future<Either<Failure, PharmacyRequest>> sendQuote(
    PharmacyRequest request,
    PharmacyQuote quote,
  ) => _sender.send(
    request: (quote: request.id, price: quote),
    resource: request.id,
    send: (String key) async =>
        await _remote.sendQuote(request.id, quote, idempotencyKey: key) ??
        request.quoted(quote),
  );

  @override
  Future<Either<Failure, PharmacyRequest>> reject(
    PharmacyRequest request, {
    required String reason,
  }) {
    // Trimmed once, so the retry key and the body can't disagree.
    final String text = reason.trim();
    return _sender.send(
      request: (reject: request.id, reason: text),
      resource: request.id,
      send: (String key) async =>
          await _remote.reject(request.id, reason: text, idempotencyKey: key) ??
          request.rejected(),
    );
  }
}
