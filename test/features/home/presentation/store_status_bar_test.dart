import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/config/locale/app_localizations.dart';
import 'package:ssm_merchant/config/themes/app_theme.dart';
import 'package:ssm_merchant/core/entities/store_availability.dart';
import 'package:ssm_merchant/core/utils/values/strings.dart';
import 'package:ssm_merchant/features/home/presentation/widgets/store_status_bar.dart';
import 'package:ssm_merchant/injection_container.dart';

import '../../../helpers/test_localizations.dart';

const StoreAvailability scheduleOutside = StoreAvailability(
  mode: AvailabilityMode.schedule,
  isAcceptingOrders: false,
  hasWorkingHours: true,
);

void main() {
  setUpAll(registerTestLocalizations);

  Future<List<AvailabilityMode>> pump(
    WidgetTester tester, {
    StoreAvailability? availability,
    bool loadFailed = false,
    bool isUpdating = false,
    VoidCallback? onRetry,
  }) async {
    final List<AvailabilityMode> picked = <AvailabilityMode>[];
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          theme: lightTheme,
          home: Directionality(
            textDirection: appLocalizations.isArLocale
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: StoreStatusBar(
                  availability: availability,
                  isUpdating: isUpdating,
                  loadFailed: loadFailed,
                  onModeChanged: picked.add,
                  onRetry: onRetry ?? () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return picked;
  }

  for (final String language in <String>['en', 'ar']) {
    group(language, () {
      setUp(() => appLocalizations.load(locale: Locale(language)));

      testWidgets('shows the three modes and the reason orders are off', (
        WidgetTester tester,
      ) async {
        await pump(tester, availability: scheduleOutside);

        expect(find.text(Strings.storeClosed), findsOneWidget);
        expect(
          find.text(Strings.availabilityScheduleClosedHint),
          findsOneWidget,
        );
        expect(find.text(Strings.availabilityModeOpen), findsOneWidget);
        expect(find.text(Strings.availabilityModeSchedule), findsOneWidget);
        expect(find.text(Strings.availabilityModeClosed), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('tapping a mode picks it', (WidgetTester tester) async {
        final List<AvailabilityMode> picked = await pump(
          tester,
          availability: scheduleOutside,
        );

        await tester.tap(find.text(Strings.availabilityModeOpen));

        expect(picked, <AvailabilityMode>[AvailabilityMode.open]);
      });

      testWidgets('tapping the current mode does nothing', (
        WidgetTester tester,
      ) async {
        final List<AvailabilityMode> picked = await pump(
          tester,
          availability: scheduleOutside,
        );

        await tester.tap(find.text(Strings.availabilityModeSchedule));

        expect(picked, isEmpty);
      });

      testWidgets('modes cannot be changed while updating', (
        WidgetTester tester,
      ) async {
        final List<AvailabilityMode> picked = await pump(
          tester,
          availability: scheduleOutside,
          isUpdating: true,
        );

        await tester.tap(
          find.text(Strings.availabilityModeOpen),
          warnIfMissed: false,
        );

        expect(picked, isEmpty);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      });

      testWidgets('open now says it ignores the working hours', (
        WidgetTester tester,
      ) async {
        await pump(
          tester,
          availability: scheduleOutside.expecting(AvailabilityMode.open),
        );

        expect(find.text(Strings.storeOpen), findsOneWidget);
        expect(find.text(Strings.availabilityOpenHint), findsOneWidget);
      });

      testWidgets('only the modes the server offers are shown', (
        WidgetTester tester,
      ) async {
        await pump(
          tester,
          availability: const StoreAvailability(
            mode: AvailabilityMode.closed,
            isAcceptingOrders: false,
            modes: <AvailabilityMode>[
              AvailabilityMode.open,
              AvailabilityMode.closed,
            ],
          ),
        );

        expect(find.text(Strings.availabilityModeSchedule), findsNothing);
      });

      testWidgets('a failed load offers a retry', (WidgetTester tester) async {
        int retries = 0;
        await pump(tester, loadFailed: true, onRetry: () => retries++);

        expect(find.text(Strings.availabilityLoadFailed), findsOneWidget);
        await tester.tap(find.text(Strings.retry));

        expect(retries, 1);
        expect(find.text(Strings.availabilityModeOpen), findsNothing);
      });
    });
  }

  tearDownAll(
    () => ServiceLocator.instance<AppLocalizations>().load(
      locale: const Locale('en'),
    ),
  );
}
