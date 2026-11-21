import 'package:equatable/equatable.dart';

import '../../../../core/services/push/push_target.dart';

/// What a notification is about; decides its icon and accent.
enum NotificationKind {
  newOrder,
  orderUpdate,
  delivery,
  wallet,

  /// `ssm.pharmacy.*`: a customer accepted or rejected a price quote.
  pharmacy,
  general,
}

/// One entry of the merchant's inbox (`GET /vendor/notifications`).
class AppNotification extends Equatable {
  /// A UUID (Laravel database notifications), not a number.
  final String id;
  final String title;
  final String body;
  final NotificationKind kind;

  /// The raw type (`ssm.pharmacy.quote_accepted`...); `''` when missing.
  final String type;

  /// Set when the notification is about an order.
  final int? orderId;

  /// Set when the notification is about a pharmacy request.
  final int? pharmacyRequestId;
  final bool isRead;
  final DateTime? createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.kind,
    required this.isRead,
    this.type = '',
    this.orderId,
    this.pharmacyRequestId,
    this.createdAt,
  });

  /// Where tapping opens; [InboxPushTarget] when nowhere (it is already in
  /// the inbox). The same rule as a push tap.
  PushTarget get target => PushTarget.resolve(
    type: type,
    orderId: orderId,
    pharmacyRequestId: pharmacyRequestId,
  );

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    title: title,
    body: body,
    kind: kind,
    type: type,
    isRead: isRead ?? this.isRead,
    orderId: orderId,
    pharmacyRequestId: pharmacyRequestId,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    body,
    kind,
    type,
    orderId,
    pharmacyRequestId,
    isRead,
    createdAt,
  ];
}
