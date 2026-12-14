import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ssm_merchant/config/locale/locale_cubit.dart';
import 'package:ssm_merchant/config/themes/app_theme.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/core/realtime/realtime_hub.dart';
import 'package:ssm_merchant/core/services/local_storage/app_shared_preferences.dart';
import 'package:ssm_merchant/core/utils/values/strings.dart';
import 'package:ssm_merchant/features/app_config/domain/entities/app_config.dart';
import 'package:ssm_merchant/features/app_config/domain/repos/app_config_repository.dart';
import 'package:ssm_merchant/features/app_config/presentation/cubit/app_config_cubit.dart';
import 'package:ssm_merchant/features/store_requests/domain/entities/store_request.dart';
import 'package:ssm_merchant/features/store_requests/presentation/cubit/request/store_request_cubit.dart';
import 'package:ssm_merchant/features/store_requests/presentation/cubit/requests/store_requests_cubit.dart';
import 'package:ssm_merchant/features/store_requests/presentation/pages/store_request_screen.dart';
import 'package:ssm_merchant/features/store_requests/presentation/pages/store_requests_screen.dart';
import 'package:ssm_merchant/features/store_requests/presentation/widgets/store_requests_attention_card.dart';
import 'package:ssm_merchant/injection_container.dart';

import '../../../helpers/test_localizations.dart';
import '../store_requests_fakes.dart';

class _ConfigRepository implements AppConfigRepository {
  @override
  AppConfig cachedConfig() => AppConfig.empty;

  @override
  Future<Either<Failure, AppConfig>> fetchConfig() async =>
      const Right(AppConfig.empty);
}

Future<void> _pump(
  WidgetTester tester,
  Widget screen,
  List<BlocProvider> providers,
) async {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MultiBlocProvider(
        providers: <BlocProvider>[
          BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
          BlocProvider<AppConfigCubit>(
            create: (_) => AppConfigCubit(repository: _ConfigRepository()),
          ),
          ...providers,
        ],
        child: MaterialApp(
          theme: lightTheme,
          home: Directionality(
            textDirection: appLocalizations.isArLocale
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: screen,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

StoreRequest _pending({List<StoreRequestImage> images = const []}) =>
    StoreRequest(
      id: 9,
      status: StoreRequestStatus.pending,
      customerName: 'Sara Ali',
      customerPhone: '+966500000000',
      requestText: '2 milk, 1 bread',
      deliveryAddress: 'Turabah, Al Salam',
      latitude: 21.2,
      longitude: 41.6,
      deliveryFee: 10,
      currency: 'SAR',
      images: images,
      imagesCount: images.length,
      submittedAt: DateTime(2026, 12, 13, 23, 43),
    );

Future<void> _sendPrice(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), '80');
  await tester.enterText(find.byType(TextFormField).at(1), '2 milk, 1 bread');
  await tester.ensureVisible(find.text(Strings.sendQuote));
  await tester.pumpAndSettle();
  await tester.tap(find.text(Strings.sendQuote));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    ServiceLocator.instance.registerLazySingleton<AppSharedPreferences>(
      () => AppSharedPreferencesImpl(instance: prefs),
    );
    if (!ServiceLocator.instance.isRegistered<RealtimeHub>()) {
      ServiceLocator.instance.registerLazySingleton<RealtimeHub>(
        RealtimeHub.new,
      );
    }
    await registerTestLocalizations();
    await initializeDateFormatting();
  });

  for (final String language in <String>['en', 'ar']) {
    group(language, () {
      setUp(() => appLocalizations.load(locale: Locale(language)));

      testWidgets('the list puts requests needing a price first', (
        WidgetTester tester,
      ) async {
        final FakeStoreRequestsRepository repository =
            FakeStoreRequestsRepository();

        await _pump(tester, const StoreRequestsScreen(), <BlocProvider>[
          BlocProvider<StoreRequestsCubit>(
            create: (_) => StoreRequestsCubit(repository: repository)..load(),
          ),
        ]);

        expect(
          find.text('${Strings.storeRequestsAwaitingPrice} (2)'),
          findsOneWidget,
        );
        expect(find.text('${Strings.storeRequestsOthers} (1)'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('pricing a pending request sends it', (
        WidgetTester tester,
      ) async {
        final FakeStoreRequestsRepository repository =
            FakeStoreRequestsRepository()
              ..requestResult = Right(
                _pending(
                  images: const <StoreRequestImage>[StoreRequestImage(id: 5)],
                ),
              );

        await _pump(
          tester,
          const StoreRequestScreen(requestId: 9),
          <BlocProvider>[
            BlocProvider<StoreRequestCubit>(
              create: (_) => StoreRequestCubit(repository: repository)..load(9),
            ),
          ],
        );
        // Customer text is bidi-isolated, hence `textContaining`.
        expect(find.textContaining('2 milk, 1 bread'), findsWidgets);
        expect(find.text(Strings.storeRequestPhotos), findsOneWidget);
        expect(repository.imageCalls, <String>['id:5']);

        await _sendPrice(tester);

        expect(repository.quotes.single.itemsAmount, 80);
        expect(repository.quotes.single.validMinutes, 60);
        expect(find.text(Strings.quoteSent), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('422 not actionable shows the message and the new state', (
        WidgetTester tester,
      ) async {
        final FakeStoreRequestsRepository repository =
            FakeStoreRequestsRepository()..requestResult = Right(_pending());

        await _pump(
          tester,
          const StoreRequestScreen(requestId: 9),
          <BlocProvider>[
            BlocProvider<StoreRequestCubit>(
              create: (_) => StoreRequestCubit(repository: repository)..load(9),
            ),
          ],
        );
        repository
          ..quoteResult = const Left(
            ConflictFailure(code: 'store_request_quote_not_actionable'),
          )
          ..requestResult = const Right(
            StoreRequest(
              id: 9,
              status: StoreRequestStatus.cancelled,
              rejectionReason: 'customer_cancelled',
            ),
          );

        await _sendPrice(tester);

        expect(find.text(Strings.storeRequestNotActionable), findsOneWidget);
        expect(find.text(Strings.storeRequestCancelled), findsOneWidget);
        // Closed: no form and no reject button any more.
        expect(find.text(Strings.sendQuote), findsNothing);
        expect(find.text(Strings.rejectPharmacyRequest), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('an accepted request links to its order', (
        WidgetTester tester,
      ) async {
        final FakeStoreRequestsRepository repository =
            FakeStoreRequestsRepository()
              ..requestResult = const Right(
                StoreRequest(
                  id: 9,
                  status: StoreRequestStatus.converted,
                  deliveryFee: 10,
                  totalAmount: 90,
                  orderId: 100300,
                  quote: StoreRequestQuote(itemsAmount: 80, summary: 'x'),
                ),
              );

        await _pump(
          tester,
          const StoreRequestScreen(requestId: 9),
          <BlocProvider>[
            BlocProvider<StoreRequestCubit>(
              create: (_) => StoreRequestCubit(repository: repository)..load(9),
            ),
          ],
        );

        expect(find.textContaining(Strings.viewConvertedOrder), findsOneWidget);
        expect(find.text(Strings.sendQuote), findsNothing);
        expect(tester.takeException(), isNull);
      });
    });
  }

  group('home attention card', () {
    // The card animates and polls, so it is pumped, never settled.
    Future<void> pumpCard(
      WidgetTester tester,
      StoreRequestsCubit cubit,
      VoidCallback onOpen,
    ) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            theme: lightTheme,
            home: Scaffold(
              body: BlocProvider<StoreRequestsCubit>.value(
                value: cubit,
                child: StoreRequestsAttentionCard(onOpen: onOpen),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('counts the requests waiting for a price', (
      WidgetTester tester,
    ) async {
      await appLocalizations.load(locale: const Locale('en'));
      final StoreRequestsCubit cubit = StoreRequestsCubit(
        repository: FakeStoreRequestsRepository(),
      );
      addTearDown(cubit.close);
      int opened = 0;

      await pumpCard(tester, cubit, () => opened++);

      expect(find.text(Strings.storeRequestsAwaitingPrice), findsOneWidget);
      expect(
        find.text('2 ${Strings.storeRequestsWaitingForPrice}'),
        findsOneWidget,
      );
      await tester.tap(find.text(Strings.view));
      expect(opened, 1);
    });

    testWidgets('stays tappable after a failed load', (
      WidgetTester tester,
    ) async {
      await appLocalizations.load(locale: const Locale('en'));
      final FakeStoreRequestsRepository repository =
          FakeStoreRequestsRepository();
      repository.pages[1] = const Left(NetworkFailure(message: 'offline'));
      final StoreRequestsCubit cubit = StoreRequestsCubit(
        repository: repository,
      );
      addTearDown(cubit.close);
      int opened = 0;

      await pumpCard(tester, cubit, () => opened++);
      await tester.tap(find.text(Strings.view));

      expect(opened, 1);
      expect(find.text(Strings.storeRequestsTitle), findsOneWidget);
    });
  });
}
