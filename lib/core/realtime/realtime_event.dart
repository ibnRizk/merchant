import '../utils/notification_payload.dart';

/// What happened on the merchant's private channel. Every event is a refresh
/// signal only: screens re-read the REST endpoint they show, they never
/// trust the event payload as data.
enum RealtimeEventType {
  orderCreated('ssm.order.created'),

  /// Includes cancellations and rejections.
  orderStatusChanged('ssm.order.status_changed'),
  driverAssigned('ssm.driver.assigned'),
  dispatchAssignmentFailed('ssm.dispatch.assignment_failed'),
  notificationCreated('ssm.notification.created'),

  /// Not sent by the server: raised after the socket reconnects, since any
  /// event in between was missed. Everything should refresh.
  resync(null);

  const RealtimeEventType(this.wireName);

  /// The Pusher event name. Laravel Echo writes it with a leading dot
  /// (`.ssm.order.created`) to skip its namespace; the wire has none.
  final String? wireName;
}

class RealtimeEvent {
  final RealtimeEventType type;

  /// The order the event is about, when the payload names one.
  final int? orderId;

  /// For [RealtimeEventType.notificationCreated]: the notification's type
  /// (`ssm.pharmacy.quote_accepted`...); `''` when the payload has none.
  final String notificationType;

  /// The pharmacy request the event is about, when the payload names one.
  final int? pharmacyRequestId;

  const RealtimeEvent(
    this.type, {
    this.orderId,
    this.notificationType = '',
    this.pharmacyRequestId,
  });

  static const RealtimeEvent resync = RealtimeEvent(RealtimeEventType.resync);

  /// `null` for events this app doesn't handle (including `pusher:*`).
  static RealtimeEvent? fromWire(String name, Map<String, dynamic>? data) {
    final String bare = name.startsWith('.') ? name.substring(1) : name;
    for (final RealtimeEventType type in RealtimeEventType.values) {
      if (type.wireName == bare) {
        final NotificationPayload payload = NotificationPayload(data);
        return RealtimeEvent(
          type,
          orderId: payload.orderId,
          notificationType: payload.type,
          pharmacyRequestId: payload.pharmacyRequestId,
        );
      }
    }
    return null;
  }

  /// Orders, the dashboard counts and history may have changed.
  bool get affectsOrders => type != RealtimeEventType.notificationCreated;

  /// The inbox and its unread count may have changed. Order events usually
  /// come with a notification, but that one has its own event; a resync
  /// covers anything missed.
  bool get affectsNotifications =>
      type == RealtimeEventType.notificationCreated ||
      type == RealtimeEventType.resync;

  /// True when this event may concern order [id]. Events without an order
  /// id count as "maybe", so a screen never misses its update.
  bool concernsOrder(int id) =>
      affectsOrders && (orderId == null || orderId == id);

  /// Pharmacy requests may have changed. No `ssm.pharmacy.*` socket event
  /// exists: the customer's answer to a quote arrives as a notification
  /// (one without a type counts as "maybe"), and an accepted quote also
  /// creates an order.
  bool get affectsPharmacy => switch (type) {
    RealtimeEventType.resync || RealtimeEventType.orderCreated => true,
    RealtimeEventType.notificationCreated =>
      notificationType.isEmpty ||
          notificationType.toLowerCase().contains('pharmacy') ||
          pharmacyRequestId != null,
    _ => false,
  };

  /// True when this event may concern pharmacy request [id]. Events without
  /// a request id count as "maybe", like [concernsOrder].
  bool concernsPharmacyRequest(int id) =>
      affectsPharmacy && (pharmacyRequestId == null || pharmacyRequestId == id);

  @override
  bool operator ==(Object other) =>
      other is RealtimeEvent &&
      other.type == type &&
      other.orderId == orderId &&
      other.notificationType == notificationType &&
      other.pharmacyRequestId == pharmacyRequestId;

  @override
  int get hashCode =>
      Object.hash(type, orderId, notificationType, pharmacyRequestId);

  @override
  String toString() =>
      'RealtimeEvent($type, orderId: $orderId, '
      'notificationType: $notificationType, '
      'pharmacyRequestId: $pharmacyRequestId)';
}
