import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/utils/notification_payload.dart';

void main() {
  entityPairTests();
  test('reads the type and ids at the top level', () {
    final NotificationPayload p = NotificationPayload(const <String, dynamic>{
      'type': 'ssm.pharmacy.quote_accepted',
      'pharmacy_request_id': 12,
      'order_id': '100120',
    });

    expect(p.type, 'ssm.pharmacy.quote_accepted');
    expect(p.isPharmacy, isTrue);
    expect(p.pharmacyRequestId, 12);
    expect(p.orderId, 100120);
  });

  test('looks inside data and data.payload', () {
    final NotificationPayload p = NotificationPayload(const <String, dynamic>{
      'id': 'uuid',
      'data': <String, dynamic>{
        'event': 'ssm.pharmacy.quote_rejected',
        'payload': <String, dynamic>{'pharmacy_request_id': '7'},
      },
    });

    expect(p.type, 'ssm.pharmacy.quote_rejected');
    expect(p.pharmacyRequestId, 7);
    expect(p.orderId, isNull);
  });

  test('decodes nested maps that FCM sent as JSON text', () {
    final NotificationPayload p = NotificationPayload(const <String, dynamic>{
      'type': 'ssm.pharmacy.quote_rejected',
      'payload': '{"pharmacy_request": {"id": 9}}',
    });

    expect(p.pharmacyRequestId, 9);
  });

  test('a bare request_id counts only on a pharmacy notification', () {
    expect(
      NotificationPayload(const <String, dynamic>{
        'type': 'ssm.pharmacy.quote_rejected',
        'request_id': 4,
      }).pharmacyRequestId,
      4,
    );
    expect(
      NotificationPayload(const <String, dynamic>{
        'type': 'ssm.withdraw.approved',
        'request_id': 4,
      }).pharmacyRequestId,
      isNull,
    );
  });

  test('reads an order nested as {order: {id}}', () {
    expect(
      NotificationPayload(const <String, dynamic>{
        'order': <String, dynamic>{'id': 55},
      }).orderId,
      55,
    );
  });

  test('missing, zero or malformed ids are null', () {
    final NotificationPayload p = NotificationPayload(const <String, dynamic>{
      'order_id': '',
      'pharmacy_request_id': 0,
      'payload': '{not json',
    });

    expect(p.orderId, isNull);
    expect(p.pharmacyRequestId, isNull);
    expect(NotificationPayload(null).type, '');
  });
}

void entityPairTests() {
  group('entity_type / entity_id', () {
    test('an order entity gives the order id', () {
      final NotificationPayload p = NotificationPayload(const <String, dynamic>{
        'type': 'ssm.order.created',
        'entity_type': 'order',
        'entity_id': '55',
      });
      expect(p.orderId, 55);
      expect(p.pharmacyRequestId, isNull);
    });

    test('a pharmacy request entity gives the request id', () {
      final NotificationPayload p = NotificationPayload(const <String, dynamic>{
        'entity_type': 'pharmacy_request',
        'entity_id': 8,
      });
      expect(p.pharmacyRequestId, 8);
      expect(p.orderId, isNull);
    });

    test('an unknown entity type is ignored', () {
      final NotificationPayload p = NotificationPayload(const <String, dynamic>{
        'entity_type': 'store_request',
        'entity_id': 3,
      });
      expect(p.orderId, isNull);
      expect(p.pharmacyRequestId, isNull);
    });
  });
}
