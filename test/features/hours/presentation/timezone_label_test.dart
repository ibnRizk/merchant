import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/utils/values/strings.dart';
import 'package:ssm_merchant/features/hours/presentation/utils/timezone_label.dart';
import 'package:ssm_merchant/injection_container.dart';

import '../../../helpers/test_localizations.dart';

void main() {
  setUpAll(registerTestLocalizations);

  test('Asia/Riyadh reads as Riyadh time', () {
    expect(timezoneLabel('Asia/Riyadh'), Strings.riyadhTime);
    expect(timezoneLabel('Asia/Riyadh'), 'Riyadh time');
  });

  test('Arabic says بتوقيت الرياض', () async {
    await appLocalizations.load(locale: const Locale('ar'));
    addTearDown(() => appLocalizations.load(locale: const Locale('en')));

    expect(timezoneLabel('Asia/Riyadh'), 'بتوقيت الرياض');
  });

  test('another zone is named as sent', () {
    expect(timezoneLabel(' Asia/Dubai '), 'Time zone: Asia/Dubai');
  });

  test('no zone shows nothing', () {
    expect(timezoneLabel(''), '');
  });
}
