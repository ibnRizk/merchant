import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/services/push/push_notification_service.dart';

void main() {
  test('uses the notification block when there is one', () {
    final text = PushNotificationService.displayTextOf(
      const RemoteMessage(
        notification: RemoteNotification(title: 'New order', body: '#12'),
        data: <String, dynamic>{'type': 'ssm.order.created'},
      ),
    );
    expect(text?.title, 'New order');
    expect(text?.body, '#12');
  });

  test('falls back to title/body in data', () {
    final text = PushNotificationService.displayTextOf(
      const RemoteMessage(data: <String, dynamic>{'title': 'T', 'body': 'B'}),
    );
    expect(text?.title, 'T');
    expect(text?.body, 'B');
  });

  test('a data-only push without text still shows a generic notice', () {
    final text = PushNotificationService.displayTextOf(
      const RemoteMessage(
        data: <String, dynamic>{'type': 'ssm.order.created', 'order_id': '5'},
      ),
    );
    expect(text, isNotNull);
    expect(text!.body, isNotEmpty);
  });

  test('a data-only new store request says it needs pricing', () {
    final text = PushNotificationService.displayTextOf(
      const RemoteMessage(
        data: <String, dynamic>{
          'type': 'ssm.store_request.submitted',
          'entity_type': 'store_request',
          'entity_id': '9',
        },
      ),
    );
    expect(text!.body, contains('طلب جديد يحتاج إلى تسعير'));
    expect(text.body, contains('#9'));
  });

  test('a data-only accepted or declined price says so', () {
    String bodyOf(String type) =>
        PushNotificationService.displayTextOf(
          RemoteMessage(data: <String, dynamic>{'type': type}),
        )!.body;

    expect(
      bodyOf('ssm.store_request.quote_accepted'),
      contains('accepted your price'),
    );
    expect(
      bodyOf('ssm.store_request.quote_rejected'),
      contains('declined your price'),
    );
  });

  test('a message with nothing at all shows nothing', () {
    expect(PushNotificationService.displayTextOf(const RemoteMessage()), isNull);
  });
}
