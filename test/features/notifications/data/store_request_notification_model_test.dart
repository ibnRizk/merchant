import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/services/push/push_target.dart';
import 'package:ssm_merchant/features/notifications/data/models/notification_models.dart';
import 'package:ssm_merchant/features/notifications/domain/entities/app_notification.dart';

void main() {
  test('an inbox store-request entity opens that request', () {
    final AppNotification n = AppNotificationModel.fromJson(
      const <String, dynamic>{
        'id': 'uuid-1',
        'title': 'طلب جديد يحتاج إلى تسعير',
        'type': 'ssm.store_request.submitted',
        'entity': <String, dynamic>{'type': 'store_request', 'id': 9},
        'is_read': false,
      },
    );

    expect(n.storeRequestId, 9);
    expect(n.kind, NotificationKind.storeRequest);
    expect(n.target, const StoreRequestPushTarget(9));
  });

  test('an inbox order entity opens the order', () {
    final AppNotification n = AppNotificationModel.fromJson(
      const <String, dynamic>{
        'id': 'uuid-2',
        'type': 'ssm.order.created',
        'entity': <String, dynamic>{'type': 'order', 'id': 100120},
      },
    );

    expect(n.target, const OrderPushTarget(100120));
  });

  test('an inbox pharmacy entity opens the pharmacy request', () {
    final AppNotification n = AppNotificationModel.fromJson(
      const <String, dynamic>{
        'id': 'uuid-3',
        'type': 'ssm.pharmacy.quote_rejected',
        'entity': <String, dynamic>{'type': 'pharmacy_request', 'id': 12},
      },
    );

    expect(n.kind, NotificationKind.pharmacy);
    expect(n.target, const PharmacyRequestPushTarget(12));
  });

  test('marking it read keeps the request it opens', () {
    final AppNotification n = AppNotificationModel.fromJson(
      const <String, dynamic>{
        'id': 'uuid-4',
        'type': 'ssm.store_request.quote_accepted',
        'entity': <String, dynamic>{'type': 'store_request', 'id': 9},
      },
    );

    expect(n.copyWith(isRead: true).target, const StoreRequestPushTarget(9));
  });
}
