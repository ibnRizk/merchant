import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/realtime/realtime_event.dart';
import 'package:ssm_merchant/core/services/push/push_target.dart';
import 'package:ssm_merchant/core/utils/notification_payload.dart';

void main() {
  group('NotificationPayload.storeRequestId', () {
    test('push data: entity_type store_request with entity_id as text', () {
      final NotificationPayload p = NotificationPayload(const <String, dynamic>{
        'type': 'ssm.store_request.submitted',
        'entity_type': 'store_request',
        'entity_id': '9',
      });

      expect(p.storeRequestId, 9);
      expect(p.entityType, 'store_request');
    });

    test('inbox: the nested entity {type, id}', () {
      final NotificationPayload p = NotificationPayload(const <String, dynamic>{
        'id': 'uuid',
        'type': 'ssm.store_request.quote_rejected',
        'entity': <String, dynamic>{'type': 'store_request', 'id': 7},
      });

      expect(p.entityType, 'store_request');
      expect(p.storeRequestId, 7);
    });

    test('inbox: an order entity gives the order id, not a request', () {
      final NotificationPayload p = NotificationPayload(const <String, dynamic>{
        'type': 'ssm.order.created',
        'entity': <String, dynamic>{'type': 'order', 'id': 100},
      });

      expect(p.orderId, 100);
      expect(p.storeRequestId, isNull);
    });

    test('a bare request_id counts only on a store-request type', () {
      expect(
        NotificationPayload(const <String, dynamic>{
          'type': 'ssm.store_request.submitted',
          'request_id': '6',
        }).storeRequestId,
        6,
      );
      expect(
        NotificationPayload(const <String, dynamic>{
          'type': 'ssm.order.created',
          'request_id': '6',
        }).storeRequestId,
        isNull,
      );
    });

    test('a pharmacy entity is not a store request', () {
      final NotificationPayload p = NotificationPayload(const <String, dynamic>{
        'type': 'ssm.pharmacy.quote_accepted',
        'entity_type': 'pharmacy_request',
        'entity_id': '12',
      });

      expect(p.storeRequestId, isNull);
      expect(p.pharmacyRequestId, 12);
    });
  });

  group('PushTarget for store requests', () {
    test('a new request opens the store request screen', () {
      expect(
        PushTarget.fromData(const <String, dynamic>{
          'type': 'ssm.store_request.submitted',
          'entity_type': 'store_request',
          'entity_id': '9',
        }),
        const StoreRequestPushTarget(9),
      );
    });

    test('an accepted price opens the request, even with an order id', () {
      expect(
        PushTarget.fromData(const <String, dynamic>{
          'type': 'ssm.store_request.quote_accepted',
          'entity_type': 'store_request',
          'entity_id': '9',
          'order_id': '100200',
        }),
        const StoreRequestPushTarget(9),
      );
    });

    test('an order entity opens the order', () {
      expect(
        PushTarget.fromData(const <String, dynamic>{
          'type': 'ssm.store_request.quote_accepted',
          'entity_type': 'order',
          'entity_id': '100200',
        }),
        const OrderPushTarget(100200),
      );
    });

    test('a pharmacy request still opens the pharmacy screen', () {
      expect(
        PushTarget.fromData(const <String, dynamic>{
          'type': 'ssm.pharmacy.quote_rejected',
          'entity_type': 'pharmacy_request',
          'entity_id': '12',
        }),
        const PharmacyRequestPushTarget(12),
      );
    });

    test('a store-request notification without an id opens the inbox', () {
      expect(
        PushTarget.fromData(const <String, dynamic>{
          'type': 'ssm.store_request.quote_rejected',
        }),
        const InboxPushTarget(),
      );
    });
  });

  group('RealtimeEvent and store requests', () {
    RealtimeEvent notification(Map<String, dynamic> data) =>
        RealtimeEvent.fromWire('ssm.notification.created', data)!;

    test('a submitted request refreshes the requests, not the orders', () {
      final RealtimeEvent event = notification(const <String, dynamic>{
        'type': 'ssm.store_request.submitted',
        'entity_type': 'store_request',
        'entity_id': '9',
      });

      expect(event.storeRequestId, 9);
      expect(event.affectsStoreRequests, isTrue);
      expect(event.affectsOrders, isFalse);
    });

    test('an accepted price refreshes the requests and the orders', () {
      final RealtimeEvent event = notification(const <String, dynamic>{
        'type': 'ssm.store_request.quote_accepted',
        'entity_type': 'store_request',
        'entity_id': '9',
      });

      expect(event.affectsStoreRequests, isTrue);
      expect(event.affectsOrders, isTrue);
    });

    test('a declined price refreshes the requests', () {
      final RealtimeEvent event = notification(const <String, dynamic>{
        'type': 'ssm.store_request.quote_rejected',
        'entity_type': 'store_request',
        'entity_id': '9',
      });

      expect(event.affectsStoreRequests, isTrue);
      expect(event.affectsOrders, isFalse);
    });

    test('a pharmacy notification does not touch store requests', () {
      final RealtimeEvent event = notification(const <String, dynamic>{
        'type': 'ssm.pharmacy.quote_rejected',
        'pharmacy_request_id': '3',
      });

      expect(event.affectsStoreRequests, isFalse);
    });

    test('an event named after a store-request type is understood', () {
      final RealtimeEvent? event = RealtimeEvent.fromWire(
        '.ssm.store_request.submitted',
        const <String, dynamic>{
          'entity_type': 'store_request',
          'entity_id': '9',
        },
      );

      expect(event?.notificationType, 'ssm.store_request.submitted');
      expect(event?.affectsStoreRequests, isTrue);
      expect(event?.affectsNotifications, isTrue);
    });

    test('concerns only the request it names', () {
      final RealtimeEvent event = notification(const <String, dynamic>{
        'type': 'ssm.store_request.quote_accepted',
        'entity_type': 'store_request',
        'entity_id': '9',
      });

      expect(event.concernsStoreRequest(9), isTrue);
      expect(event.concernsStoreRequest(6), isFalse);
    });

    test('a resync and a new order may concern any request', () {
      expect(RealtimeEvent.resync.concernsStoreRequest(6), isTrue);
      expect(
        RealtimeEvent.fromWire(
          'ssm.order.created',
          null,
        )!.concernsStoreRequest(6),
        isTrue,
      );
    });
  });
}
