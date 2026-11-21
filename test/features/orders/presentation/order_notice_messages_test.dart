import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/config/themes/app_theme.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/core/utils/values/strings.dart';
import 'package:ssm_merchant/features/orders/domain/entities/order_status.dart';
import 'package:ssm_merchant/features/orders/domain/order_failures.dart';
import 'package:ssm_merchant/features/orders/presentation/cubit/order_notice.dart';
import 'package:ssm_merchant/features/orders/presentation/utils/order_notice_messages.dart';

import '../../../helpers/test_localizations.dart';

void main() {
  setUpAll(registerTestLocalizations);

  group('staleOrderNotice', () {
    test('a refused accept carries the trimmed server message', () {
      final OrderNotice notice = staleOrderNotice(
        const TransitionRejectedFailure(message: ' Order already handled '),
        OrderAction.accept,
      );

      expect(
        (notice as OrderNoLongerAcceptableNotice).serverMessage,
        'Order already handled',
      );
    });

    test('a 404 on accept is the generic conflict', () {
      expect(
        staleOrderNotice(
          const TransitionRejectedFailure(notFound: true),
          OrderAction.accept,
        ),
        isA<OrderConflictNotice>(),
      );
    });

    test('a refused transition on another command is the generic conflict', () {
      expect(
        staleOrderNotice(
          const TransitionRejectedFailure(),
          OrderAction.startPreparing,
        ),
        isA<OrderConflictNotice>(),
      );
    });

    test('a 409 version conflict on accept is the generic conflict', () {
      expect(
        staleOrderNotice(const ConflictFailure(), OrderAction.accept),
        isA<OrderConflictNotice>(),
      );
    });
  });

  group('showOrderNotice', () {
    Future<void> show(WidgetTester tester, OrderNotice notice) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            theme: lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (BuildContext context) => TextButton(
                  onPressed: () => showOrderNotice(context, notice),
                  child: const Text('show'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('show'));
      await tester.pump();
    }

    testWidgets("prefers the server's localized message", (
      WidgetTester tester,
    ) async {
      await show(
        tester,
        OrderNoLongerAcceptableNotice(serverMessage: 'تم إلغاء الطلب'),
      );

      expect(find.text('تم إلغاء الطلب'), findsOneWidget);
      expect(find.text(Strings.orderNoLongerAcceptable), findsNothing);
    });

    testWidgets('falls back to the neutral message', (
      WidgetTester tester,
    ) async {
      await show(tester, OrderNoLongerAcceptableNotice());

      expect(
        find.text(
          'This order can no longer be accepted; '
          'it may have been cancelled or updated',
        ),
        findsOneWidget,
      );
    });
  });
}
