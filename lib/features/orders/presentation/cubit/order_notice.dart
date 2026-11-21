import '../../../../core/error/failures.dart';
import '../../domain/entities/order_status.dart';
import '../../domain/order_failures.dart';

/// A one-off outcome of an order command for the UI to announce. Instances
/// are never const, so a listener can tell a fresh notice apart with
/// `identical`.
sealed class OrderNotice {
  const OrderNotice();
}

final class OrderUpdatedNotice extends OrderNotice {
  final int orderId;
  final OrderStatus status;

  // Not const: each notice must be a distinct instance.
  OrderUpdatedNotice({required this.orderId, required this.status});
}

/// The order changed elsewhere (another device, or the customer cancelled)
/// since it was loaded: HTTP 409, a 422 transition or a 404. The data is
/// reloaded.
final class OrderConflictNotice extends OrderNotice {
  OrderConflictNotice();
}

/// Accepting failed because the order already left `pending_merchant`
/// (HTTP 422 `order_transition_invalid` on `accept`): the customer
/// cancelled, or it was handled elsewhere. The data is reloaded.
final class OrderNoLongerAcceptableNotice extends OrderNotice {
  /// The server's localized explanation; empty when it sent none.
  final String serverMessage;

  OrderNoLongerAcceptableNotice({this.serverMessage = ''});
}

/// The notice for a command refused as stale: the specific one when an
/// accept was refused, the generic conflict otherwise.
OrderNotice staleOrderNotice(Failure failure, OrderAction action) =>
    action == OrderAction.accept && failure.meansTransitionRefused
    ? OrderNoLongerAcceptableNotice(
        serverMessage: failure.message?.trim() ?? '',
      )
    : OrderConflictNotice();

/// Dispatch restarted for an order no driver had accepted.
final class OrderDispatchRetriedNotice extends OrderNotice {
  OrderDispatchRetriedNotice();
}

final class OrderActionFailedNotice extends OrderNotice {
  final String message;

  OrderActionFailedNotice(this.message);
}
