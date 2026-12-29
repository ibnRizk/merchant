import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/realtime/realtime_event.dart';
import 'package:ssm_merchant/core/services/push/active_chat.dart';
import 'package:ssm_merchant/core/services/push/push_notification_service.dart';
import 'package:ssm_merchant/core/services/push/push_target.dart';
import 'package:ssm_merchant/features/notifications/data/models/notification_models.dart';
import 'package:ssm_merchant/features/notifications/domain/entities/app_notification.dart';

const Map<String, dynamic> _push = <String, dynamic>{
  'type': 'ssm.order.message',
  'entity_type': 'order',
  'entity_id': '100120',
};

void main() {
  group('push', () {
    test("a chat message opens the order's chat", () {
      expect(PushTarget.fromData(_push), const OrderChatPushTarget(100120));
    });

    test('has a text although the server sends none', () {
      final text = PushNotificationService.displayTextOf(
        const RemoteMessage(data: _push),
      );

      expect(text!.body, contains('رسالة جديدة'));
      expect(text.body, contains('100120'));
    });
  });

  test('in the inbox it is a message that opens the chat', () {
    final AppNotification n = AppNotificationModel.fromJson(
      const <String, dynamic>{
        'id': 'uuid-1',
        'type': 'ssm.order.message',
        'entity': <String, dynamic>{'type': 'order', 'id': 100120},
      },
    );

    expect(n.kind, NotificationKind.message);
    expect(n.target, const OrderChatPushTarget(100120));
  });

  group('realtime', () {
    final RealtimeEvent event = RealtimeEvent.fromWire(
      '.ssm.order.message.created',
      const <String, dynamic>{
        'message': <String, dynamic>{'id': 8, 'order_id': 100120},
      },
    )!;

    test('reads the order from the message', () {
      expect(event.type, RealtimeEventType.orderMessageCreated);
      expect(event.orderId, 100120);
    });

    test("concerns that order's chat only", () {
      expect(event.concernsOrderChat(100120), isTrue);
      expect(event.concernsOrderChat(5), isFalse);
    });

    test('does not refresh the orders', () {
      expect(event.affectsOrders, isFalse);
    });

    test('a status change concerns the chat, which it may close', () {
      final RealtimeEvent status = RealtimeEvent.fromWire(
        'ssm.order.status_changed',
        const <String, dynamic>{'order_id': 5},
      )!;

      expect(status.concernsOrderChat(5), isTrue);
    });
  });

  test('hiding a chat leaves the one that replaced it', () {
    final ActiveChat chat = ActiveChat()
      ..show(1)
      ..show(2)
      ..hide(1);

    expect(chat.isShowing(2), isTrue);
  });
}
