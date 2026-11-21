import 'package:dartz/dartz.dart';

import '../error/failures.dart';
import '../error/guard_failure.dart';
import '../utils/idempotency_key.dart';

/// Sends mutations with an `Idempotency-Key`, so a retry can never act
/// twice.
///
/// A request whose last attempt failed on the network may still have been
/// applied, so its retry reuses the same key. Any other answer settles the
/// request and the next attempt gets a fresh key. Lives as long as its
/// (singleton) repository.
class IdempotentSender {
  final String Function() _newKey;

  /// Unanswered requests: their key, and the resource they act on.
  final Map<Object, ({String key, Object resource})> _unconfirmed =
      <Object, ({String key, Object resource})>{};

  IdempotentSender({String Function() newKey = generateIdempotencyKey})
    : _newKey = newKey;

  /// Runs [send] with the key for [request] (a value-equal description of
  /// the call, e.g. a record). On success, every other pending request on
  /// the same [resource] is dropped: the resource moved on, so they are
  /// stale.
  Future<Either<Failure, T>> send<T>({
    required Object request,
    required Object resource,
    required Future<T> Function(String key) send,
  }) async {
    final String key = _unconfirmed[request]?.key ?? _newKey();
    final Either<Failure, T> result = await guardFailure(() => send(key));
    result.fold(
      (Failure failure) {
        if (failure is NetworkFailure) {
          _unconfirmed[request] = (key: key, resource: resource);
        } else {
          _unconfirmed.remove(request);
        }
      },
      (_) => _unconfirmed.removeWhere(
        (_, ({String key, Object resource}) pending) =>
            pending.resource == resource,
      ),
    );
    return result;
  }
}
