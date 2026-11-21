import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/config/themes/app_theme.dart';
import 'package:ssm_merchant/core/utils/values/strings.dart';
import 'package:ssm_merchant/features/pharmacy/presentation/widgets/quote_form.dart';

import '../../../helpers/test_localizations.dart';

void main() {
  setUpAll(registerTestLocalizations);

  Future<void> pump(WidgetTester tester, {double? deliveryFee}) =>
      tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            theme: lightTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: QuoteForm(
                  onSubmit: (_) {},
                  isSending: false,
                  currency: 'SAR',
                  deliveryFee: deliveryFee,
                ),
              ),
            ),
          ),
        ),
      );

  testWidgets('previews what the customer pays as the amount is typed', (
    WidgetTester tester,
  ) async {
    await pump(tester, deliveryFee: 33);

    expect(find.text('33 SAR'), findsOneWidget);
    expect(find.text(Strings.customerTotal), findsNothing);

    await tester.enterText(find.byType(TextFormField).first, '90');
    await tester.pump();

    expect(find.text(Strings.customerTotal), findsOneWidget);
    expect(find.text('123 SAR'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no preview without a delivery fee', (WidgetTester tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextFormField).first, '90');
    await tester.pump();

    expect(find.text(Strings.customerTotal), findsNothing);
    expect(find.text(Strings.deliveryFee), findsNothing);
  });
}
