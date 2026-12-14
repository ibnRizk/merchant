import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/store_request.dart';

/// Customer requests sent to a store that orders by request. Every route
/// needs an approved store.
abstract class StoreRequestsRepository {
  /// One page of requests, newest first.
  Future<Either<Failure, StoreRequestsPage>> getRequests({int page = 1});

  Future<Either<Failure, StoreRequest>> getRequest(int id);

  /// A private photo's bytes, fetched with the merchant's session.
  Future<Either<Failure, Uint8List>> getImage(
    int requestId,
    StoreRequestImage image,
  );

  /// Sends the price. The customer then accepts, which creates a cash
  /// order, or declines. Fails with a `ConflictFailure` when the request can
  /// no longer be priced (cancelled or closed: HTTP 422
  /// `store_request_quote_not_actionable`). Safe to retry: a retry after a
  /// network failure reuses its `Idempotency-Key`.
  Future<Either<Failure, StoreRequest>> sendQuote(
    StoreRequest request,
    StoreRequestQuote quote,
  );

  /// Declines the request; [reason] is optional and may reach the customer
  /// as is. Fails with a `ConflictFailure` when it can no longer be
  /// rejected. Safe to retry, like [sendQuote].
  Future<Either<Failure, StoreRequest>> reject(
    StoreRequest request, {
    String reason = '',
  });
}
