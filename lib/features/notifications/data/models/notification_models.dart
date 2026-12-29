import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/json_values.dart';
import '../../../../core/utils/notification_payload.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/notifications_page.dart';

/// One item of `GET /vendor/notifications`. A Laravel database
/// notification: the message may sit at the top level or inside `data`, so
/// both are read.
class AppNotificationModel extends AppNotification {
  const AppNotificationModel({
    required super.id,
    required super.title,
    required super.body,
    required super.kind,
    required super.isRead,
    super.type,
    super.orderId,
    super.pharmacyRequestId,
    super.storeRequestId,
    super.createdAt,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    final String id = jsonText(json['id']);
    if (id.isEmpty) throw ServerException.unexpectedResponse();

    final Map<String, dynamic> data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : const <String, dynamic>{};
    String pick(List<String> keys) {
      for (final String key in keys) {
        final String value = jsonText(json[key] ?? data[key]);
        if (value.isNotEmpty) return value;
      }
      return '';
    }

    final String type = pick(const <String>['event', 'type', 'kind']);
    // Ids may sit at any depth (`data`, `data.payload`...); the entity is
    // `entity: {type, id}`.
    final NotificationPayload payload = NotificationPayload(json);
    final int? storeRequestId = payload.storeRequestId;
    return AppNotificationModel(
      id: id,
      title: pick(const <String>['title', 'subject']),
      body: pick(const <String>['body', 'message', 'description']),
      kind: storeRequestId != null && !type.toLowerCase().contains('pharmacy')
          ? NotificationKind.storeRequest
          : kindOf(type),
      type: type,
      orderId: payload.orderId,
      pharmacyRequestId: payload.pharmacyRequestId,
      storeRequestId: storeRequestId,
      // `is_read` per the API; `read_at` is the Laravel fallback.
      isRead: json.containsKey('is_read')
          ? isTruthy(json['is_read'])
          : json['read_at'] != null,
      createdAt: DateTime.tryParse(jsonText(json['created_at']))?.toLocal(),
    );
  }

  /// Matches on keywords, since the backend's type strings (event names or
  /// notification class names) are not a fixed list.
  static NotificationKind kindOf(String type) {
    final String t = type.toLowerCase();
    if (t == NotificationPayload.orderMessageType) {
      return NotificationKind.message;
    }
    // First: a pharmacy event may also mention its order.
    if (t.contains('pharmacy')) return NotificationKind.pharmacy;
    // Before "order": its events don't mention one, but stay specific.
    if (t.contains('store_request')) return NotificationKind.storeRequest;
    if (t.contains('driver') || t.contains('dispatch')) {
      return NotificationKind.delivery;
    }
    if (t.contains('wallet') ||
        t.contains('withdraw') ||
        t.contains('payout')) {
      return NotificationKind.wallet;
    }
    if (t.contains('order') && (t.contains('created') || t.contains('new'))) {
      return NotificationKind.newOrder;
    }
    if (t.contains('order')) return NotificationKind.orderUpdate;
    return NotificationKind.general;
  }
}

/// `{data: [...], links: {next}, meta: {current_page, last_page}}`.
class NotificationsPageModel extends NotificationsPage {
  const NotificationsPageModel({required super.items, required super.hasMore});

  factory NotificationsPageModel.fromJson(Map<String, dynamic> json) {
    final dynamic meta = json['meta'];
    final dynamic links = json['links'];
    final bool hasMore = meta is Map
        ? jsonInt(meta['current_page']) < jsonInt(meta['last_page'])
        : links is Map && links['next'] != null;
    return NotificationsPageModel(
      items: <AppNotification>[
        for (final Map<String, dynamic> item in jsonMaps(json['data']))
          AppNotificationModel.fromJson(item),
      ],
      hasMore: hasMore,
    );
  }
}
