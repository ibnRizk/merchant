import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/services/push/push_target.dart';

void main() {
  test('an order id in the data opens that order', () {
    expect(
      PushTarget.fromData(const <String, dynamic>{'order_id': '42'}),
      const OrderPushTarget(42),
    );
    expect(
      PushTarget.fromData(const <String, dynamic>{'orderId': 7}),
      const OrderPushTarget(7),
    );
  });

  test('anything else opens the inbox', () {
    expect(
      PushTarget.fromData(const <String, dynamic>{'type': 'promo'}),
      const InboxPushTarget(),
    );
    expect(
      PushTarget.fromData(const <String, dynamic>{'order_id': ''}),
      const InboxPushTarget(),
    );
    expect(
      PushTarget.fromData(const <String, dynamic>{'order_id': '0'}),
      const InboxPushTarget(),
    );
  });

  group('pharmacy notifications', () {
    test('an accepted quote opens the order it became', () {
      expect(
        PushTarget.fromData(const <String, dynamic>{
          'type': 'ssm.pharmacy.quote_accepted',
          'pharmacy_request_id': '12',
          'order_id': '100120',
        }),
        const OrderPushTarget(100120),
      );
    });

    test('an accepted quote without an order id opens the request', () {
      expect(
        PushTarget.fromData(const <String, dynamic>{
          'type': 'ssm.pharmacy.quote_accepted',
          'pharmacy_request_id': '12',
        }),
        const PharmacyRequestPushTarget(12),
      );
    });

    test('a rejected quote opens the request, even with an order id', () {
      expect(
        PushTarget.fromData(const <String, dynamic>{
          'type': 'ssm.pharmacy.quote_rejected',
          'request_id': '12',
          'order_id': '5',
        }),
        const PharmacyRequestPushTarget(12),
      );
    });

    test('a pharmacy notification without any id opens the inbox', () {
      expect(
        PushTarget.fromData(const <String, dynamic>{
          'type': 'ssm.pharmacy.quote_rejected',
        }),
        const InboxPushTarget(),
      );
    });
  });
}
