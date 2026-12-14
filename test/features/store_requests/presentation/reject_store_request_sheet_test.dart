import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/utils/values/strings.dart';
import 'package:ssm_merchant/features/store_requests/presentation/widgets/reject_store_request_sheet.dart';

import '../../../helpers/test_localizations.dart';

void main() {
  setUpAll(registerTestLocalizations);

  test('a preset sends its label', () {
    expect(
      storeRejectReasonText(StoreRejectReason.itemsUnavailable, ' '),
      Strings.storeRejectItemsUnavailable,
    );
  });

  test('a preset with a note sends both', () {
    expect(
      storeRejectReasonText(StoreRejectReason.busy, ' back at 6 '),
      '${Strings.storeRejectBusy} — back at 6',
    );
  });

  test('"other" sends the note alone', () {
    expect(
      storeRejectReasonText(StoreRejectReason.other, ' Closed today '),
      'Closed today',
    );
  });
}
