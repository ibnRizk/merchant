import '../../utils/notification_payload.dart';

/// Where a notification opens: a tapped push notification, or an inbox
/// entry (where [InboxPushTarget] means "nowhere else").
sealed class PushTarget {
  const PushTarget();

  /// Parsed from the FCM `data` block, whose values are all strings.
  factory PushTarget.fromData(Map<String, dynamic> data) {
    final NotificationPayload payload = NotificationPayload(data);
    return PushTarget.resolve(
      type: payload.type,
      orderId: payload.orderId,
      pharmacyRequestId: payload.pharmacyRequestId,
      storeRequestId: payload.storeRequestId,
    );
  }

  /// The one rule for both push taps and inbox taps:
  /// * a store-request notification opens its request (once accepted, the
  ///   request screen links to the order it became);
  /// * an accepted pharmacy quote opens the order it became, when known;
  /// * any other pharmacy notification opens its request;
  /// * a chat message opens its order's chat;
  /// * an order id opens that order (the merchant tapped to act on it);
  /// * anything else opens the inbox, where the full message is.
  factory PushTarget.resolve({
    required String type,
    int? orderId,
    int? pharmacyRequestId,
    int? storeRequestId,
  }) {
    if (storeRequestId != null) return StoreRequestPushTarget(storeRequestId);
    final String event = type.trim().toLowerCase();
    final bool isPharmacy =
        event.contains('pharmacy') || pharmacyRequestId != null;
    if (isPharmacy) {
      if (orderId != null && event.endsWith('quote_accepted')) {
        return OrderPushTarget(orderId);
      }
      if (pharmacyRequestId != null) {
        return PharmacyRequestPushTarget(pharmacyRequestId);
      }
    }
    if (orderId != null) {
      return event == NotificationPayload.orderMessageType
          ? OrderChatPushTarget(orderId)
          : OrderPushTarget(orderId);
    }
    return const InboxPushTarget();
  }
}

final class OrderPushTarget extends PushTarget {
  final int orderId;

  const OrderPushTarget(this.orderId);

  @override
  bool operator ==(Object other) =>
      other is OrderPushTarget && other.orderId == orderId;

  @override
  int get hashCode => orderId.hashCode;
}

/// The chat with the customer inside an order.
final class OrderChatPushTarget extends PushTarget {
  final int orderId;

  const OrderChatPushTarget(this.orderId);

  @override
  bool operator ==(Object other) =>
      other is OrderChatPushTarget && other.orderId == orderId;

  @override
  int get hashCode => Object.hash(OrderChatPushTarget, orderId);

  @override
  String toString() => 'OrderChatPushTarget($orderId)';
}

final class PharmacyRequestPushTarget extends PushTarget {
  final int requestId;

  const PharmacyRequestPushTarget(this.requestId);

  @override
  bool operator ==(Object other) =>
      other is PharmacyRequestPushTarget && other.requestId == requestId;

  @override
  int get hashCode => Object.hash(PharmacyRequestPushTarget, requestId);
}

final class StoreRequestPushTarget extends PushTarget {
  final int requestId;

  const StoreRequestPushTarget(this.requestId);

  @override
  bool operator ==(Object other) =>
      other is StoreRequestPushTarget && other.requestId == requestId;

  @override
  int get hashCode => Object.hash(StoreRequestPushTarget, requestId);

  @override
  String toString() => 'StoreRequestPushTarget($requestId)';
}

final class InboxPushTarget extends PushTarget {
  const InboxPushTarget();

  @override
  bool operator ==(Object other) => other is InboxPushTarget;

  @override
  int get hashCode => 0;

  @override
  String toString() => 'InboxPushTarget()';
}
