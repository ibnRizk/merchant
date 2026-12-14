import 'package:dartz/dartz.dart';

import '../../../../core/api/idempotent_sender.dart';
import '../../../../core/api/status_code.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/guard_failure.dart';
import '../../../../core/utils/idempotency_key.dart';
import '../../domain/entities/merchant_order.dart';
import '../../domain/entities/order_line.dart';
import '../../domain/order_failures.dart';
import '../../domain/params/order_command.dart';
import '../../domain/repos/orders_repository.dart';
import '../datasources/orders_remote_data_source.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  /// Page size for the history list (the API allows 1–100).
  static const int pageSize = 20;

  final OrdersRemoteDataSource _remote;

  /// Requests are keyed by the [OrderCommand], or by a
  /// `(retryDispatch: orderId)` record; the resource is the order id.
  final IdempotentSender _sender;

  OrdersRepositoryImpl({
    required OrdersRemoteDataSource remote,
    String Function() newKey = generateIdempotencyKey,
  }) : _remote = remote,
       _sender = IdempotentSender(newKey: newKey);

  @override
  Future<Either<Failure, List<MerchantOrder>>> getCurrentOrders() =>
      guardFailure(_remote.getCurrentOrders);

  @override
  Future<Either<Failure, OrderHistoryPage>> getCompletedOrders({
    required int page,
  }) => guardFailure(
    () => _remote.getCompletedOrders(page: page, limit: pageSize),
  );

  @override
  Future<Either<Failure, MerchantOrder>> getOrder(int orderId) =>
      guardFailure(() => _remote.getOrder(orderId));

  /// An order made from a priced customer request (store or pharmacy) has
  /// no catalog lines: a 404 here means "none", so the order still shows.
  /// The order itself is read by [getOrder], which still reports a 404.
  @override
  Future<Either<Failure, List<OrderLine>>> getOrderLines(int orderId) async {
    final Either<Failure, List<OrderLine>> result = await guardFailure(
      () => _remote.getOrderLines(orderId),
    );
    return result.fold(
      (Failure failure) =>
          failure is ServerFailure && failure.statusCode == StatusCode.notFound
          ? const Right<Failure, List<OrderLine>>(<OrderLine>[])
          : Left<Failure, List<OrderLine>>(failure),
      Right<Failure, List<OrderLine>>.new,
    );
  }

  @override
  Future<Either<Failure, OrderStatusChange>> sendCommand(
    OrderCommand command,
  ) => _sendOnce(
    command,
    command.orderId,
    (String key) => _remote.sendCommand(command, idempotencyKey: key),
  );

  @override
  Future<Either<Failure, Unit>> retryDispatch(int orderId) =>
      _sendOnce((retryDispatch: orderId), orderId, (String key) async {
        await _remote.retryDispatch(orderId, idempotencyKey: key);
        return unit;
      });

  /// Sends an order action with an `Idempotency-Key`, reusing the key of a
  /// [request] whose last attempt never got an answer.
  Future<Either<Failure, T>> _sendOnce<T>(
    Object request,
    int orderId,
    Future<T> Function(String key) send,
  ) async {
    final Either<Failure, T> result = await _sender.send<T>(
      request: request,
      resource: orderId,
      send: send,
    );
    return result.leftMap(
      (Failure failure) => _staleOrderFailure(failure) ?? failure,
    );
  }

  /// 422 `order_transition_invalid` and 404 mean the local copy of the order
  /// is stale. Other 422s are validation errors and keep their message.
  static Failure? _staleOrderFailure(Failure failure) {
    if (failure is! ServerFailure) return null;
    final bool transitionInvalid =
        failure.statusCode == StatusCode.unProcessableContent &&
        failure.code?.replaceAll('-', '_') == 'order_transition_invalid';
    if (!transitionInvalid && failure.statusCode != StatusCode.notFound) {
      return null;
    }
    return TransitionRejectedFailure(
      message: failure.message,
      notFound: !transitionInvalid,
    );
  }
}
