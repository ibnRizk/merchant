import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/config/themes/app_theme.dart';
import 'package:ssm_merchant/core/utils/values/strings.dart';
import 'package:ssm_merchant/features/pharmacy/presentation/widgets/reject_request_sheet.dart';
import 'package:ssm_merchant/injection_container.dart';

import '../../../helpers/test_localizations.dart';

void main() {
  setUpAll(registerTestLocalizations);

  group('pharmacyRejectReasonText', () {
    test('a preset sends its readable label, never a code', () {
      expect(
        pharmacyRejectReasonText(PharmacyRejectReason.medicineUnavailable, ''),
        'Medicine not available',
      );
    });

    test('a note is appended to the preset', () {
      expect(
        pharmacyRejectReasonText(
          PharmacyRejectReason.prescriptionUnclear,
          '  please upload a clearer photo ',
        ),
        'Prescription is unclear — please upload a clearer photo',
      );
    });

    test('"other" sends the typed text alone', () {
      expect(
        pharmacyRejectReasonText(PharmacyRejectReason.other, ' Closed today '),
        'Closed today',
      );
    });

    test('labels follow the app language', () async {
      await appLocalizations.load(locale: const Locale('ar'));
      addTearDown(() => appLocalizations.load(locale: const Locale('en')));

      expect(
        pharmacyRejectReasonText(
          PharmacyRejectReason.medicineUnavailable,
          'نفد من المخزون',
        ),
        'الدواء غير متوفر — نفد من المخزون',
      );
    });
  });

  group('sheet', () {
    Future<List<String?>> open(WidgetTester tester) async {
      final List<String?> results = <String?>[];
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            theme: lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (BuildContext context) => TextButton(
                  onPressed: () async => results.add(
                    await showRejectPharmacyRequestSheet(context),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return results;
    }

    FilledButton confirm(WidgetTester tester) => tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, Strings.rejectPharmacyRequest),
    );

    testWidgets('"other" needs a typed reason before it can be sent', (
      WidgetTester tester,
    ) async {
      final List<String?> results = await open(tester);

      await tester.tap(find.text(Strings.rejectReasonOther));
      await tester.pump();
      expect(confirm(tester).onPressed, isNull);
      expect(find.text(Strings.pharmacyRejectOtherHint), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Closed for inventory');
      await tester.pump();
      expect(confirm(tester).onPressed, isNotNull);

      await tester.tap(
        find.widgetWithText(FilledButton, Strings.rejectPharmacyRequest),
      );
      await tester.pumpAndSettle();

      expect(results, <String?>['Closed for inventory']);
    });

    testWidgets('a preset can be sent without a note', (
      WidgetTester tester,
    ) async {
      final List<String?> results = await open(tester);

      await tester.tap(find.text(Strings.pharmacyRejectMedicineUnavailable));
      await tester.pump();
      await tester.tap(
        find.widgetWithText(FilledButton, Strings.rejectPharmacyRequest),
      );
      await tester.pumpAndSettle();

      expect(results, <String?>[Strings.pharmacyRejectMedicineUnavailable]);
    });

    testWidgets('dismissing sends nothing', (WidgetTester tester) async {
      final List<String?> results = await open(tester);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(results, <String?>[null]);
    });
  });
}
