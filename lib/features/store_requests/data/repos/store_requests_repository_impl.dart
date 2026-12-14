import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../../../core/api/idempotent_sender.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/guard_failure.dart';
import '../../../../core/utils/idempotency_key.dart';
import '../../domain/entities/store_request.dart';
import '../../domain/repos/store_requests_repository.dart';
import '../datasources/store_requests_remote_data_source.dart';

class StoreRequestsRepositoryImpl implements StoreRequestsRepository {
  /// Requests per page, as the API is documented to be called.
  static const int pageSize = 15;

  final StoreRequestsRemoteDataSource _remote;
  final DateTime Function() _now;

  /// Requests are keyed by `(price: id, quote)` or `(reject: id, reason)`;
  /// the resource is the request id.
  final IdempotentSender _sender;

  StoreRequestsRepositoryImpl({
    required StoreRequestsRemoteDataSource remote,
    String Function() newKey = generateIdempotencyKey,
    DateTime Function() now = DateTime.now,
  }) : _remote = remote,
       _now = now,
       _sender = IdempotentSender(newKey: newKey);

  @override
  Future<Either<Failure, StoreRequestsPage>> getRequests({int page = 1}) =>
      guardFailure(() => _remote.getRequests(page: page, limit: pageSize));

  @override
  Future<Either<Failure, StoreRequest>> getRequest(int id) =>
      guardFailure(() => _remote.getRequest(id));

  @override
  Future<Either<Failure, Uint8List>> getImage(
    int requestId,
    StoreRequestImage image,
  ) => guardFailure(() => _remote.getImage(requestId, image));

  /// The response may carry only a status; the request is then updated
  /// locally with the price that was sent.
  @override
  Future<Either<Failure, StoreRequest>> sendQuote(
    StoreRequest request,
    StoreRequestQuote quote,
  ) => _sender.send(
    request: (price: request.id, quote: quote),
    resource: request.id,
    send: (String key) async =>
        await _remote.sendQuote(request.id, quote, idempotencyKey: key) ??
        request.quoted(quote, at: _now()),
  );

  @override
  Future<Either<Failure, StoreRequest>> reject(
    StoreRequest request, {
    String reason = '',
  }) {
    // Trimmed once, so the retry key and the body can't disagree.
    final String text = reason.trim();
    return _sender.send(
      request: (reject: request.id, reason: text),
      resource: request.id,
      send: (String key) async =>
          await _remote.reject(request.id, reason: text, idempotencyKey: key) ??
          request.rejected(reason: text),
    );
  }
}
