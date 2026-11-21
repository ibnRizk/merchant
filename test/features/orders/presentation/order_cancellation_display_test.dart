import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/utils/values/strings.dart';
import 'package:ssm_merchant/features/orders/domain/entities/merchant_order.dart';
import 'package:ssm_merchant/features/orders/domain/entities/order_status.dart';
import 'package:ssm_merchant/features/orders/presentation/utils/order_display.dart';

import '../../../helpers/test_localizations.dart';

MerchantOrder cancelled({String by = '', String reason = ''}) => MerchantOrder(
  id: 1,
  status: OrderStatus.cancelled,
  amount: 10,
  cancelledBy: by,
  cancellationReason: reason,
);

/// Strips the bidi isolate marks the display text is wrapped in.
String plain(String text) => text.replaceAll(
  RegExp('[${String.fromCharCode(0x2066)}-${String.fromCharCode(0x2069)}]'),
  '',
);

void main() {
  setUpAll(registerTestLocalizations);

  test('known actors are localized', () {
    expect(cancelled(by: 'admin').cancelledByLabel, Strings.cancelledByAdmin);
    expect(
      cancelled(by: 'Customer').cancelledByLabel,
      Strings.cancelledByCustomer,
    );
    expect(cancelled(by: 'vendor').cancelledByLabel, Strings.cancelledByStore);
    expect(
      cancelled(by: 'delivery-man').cancelledByLabel,
      Strings.cancelledByDriver,
    );
  });

  test('an unknown or missing actor shows nothing rather than a guess', () {
    expect(cancelled(by: 'robot').cancelledByLabel, isEmpty);
    expect(cancelled().cancelledByLabel, isEmpty);
  });

  test('reason codes are localized', () {
    expect(
      plain(cancelled(reason: 'delivery_failed').cancellationReasonLabel),
      Strings.cancelReasonDeliveryFailed,
    );
    expect(
      plain(cancelled(reason: 'item_unavailable').cancellationReasonLabel),
      Strings.rejectReasonItemUnavailable,
    );
  });

  test('free-text reasons are shown as sent', () {
    expect(
      plain(cancelled(reason: 'Driver never arrived').cancellationReasonLabel),
      'Driver never arrived',
    );
  });
}
