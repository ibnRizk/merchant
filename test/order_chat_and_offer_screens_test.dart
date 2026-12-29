import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ssm_merchant/config/locale/locale_cubit.dart';
import 'package:ssm_merchant/config/routes/app_routes.dart';
import 'package:ssm_merchant/config/themes/app_theme.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/core/realtime/realtime_event.dart';
import 'package:ssm_merchant/core/realtime/realtime_hub.dart';
import 'package:ssm_merchant/core/services/local_storage/app_shared_preferences.dart';
import 'package:ssm_merchant/core/services/push/active_chat.dart';
import 'package:ssm_merchant/core/utils/values/strings.dart';
import 'package:ssm_merchant/core/widgets/brand_back_button.dart';
import 'package:ssm_merchant/features/app_config/domain/entities/app_config.dart';
import 'package:ssm_merchant/features/app_config/domain/repos/app_config_repository.dart';
import 'package:ssm_merchant/features/app_config/presentation/cubit/app_config_cubit.dart';
import 'package:ssm_merchant/features/menu/domain/entities/product.dart';
import 'package:ssm_merchant/features/menu/domain/entities/product_offer.dart';
import 'package:ssm_merchant/features/menu/presentation/cubit/product_form/product_form_cubit.dart';
import 'package:ssm_merchant/features/menu/presentation/pages/product_form_screen.dart';
import 'package:ssm_merchant/features/menu/presentation/widgets/product_card.dart';
import 'package:ssm_merchant/features/notifications/domain/entities/app_notification.dart';
import 'package:ssm_merchant/features/notifications/domain/entities/notifications_page.dart';
import 'package:ssm_merchant/features/order_chat/domain/entities/order_message.dart';
import 'package:ssm_merchant/features/order_chat/presentation/cubit/chat_unread/chat_unread_cubit.dart';
import 'package:ssm_merchant/features/order_chat/presentation/cubit/order_chat/order_chat_cubit.dart';
import 'package:ssm_merchant/features/order_chat/presentation/pages/order_chat_screen.dart';
import 'package:ssm_merchant/features/order_chat/presentation/widgets/chat_photo.dart';
import 'package:ssm_merchant/features/order_chat/presentation/widgets/order_chat_button.dart';
import 'package:ssm_merchant/injection_container.dart';

import 'features/menu/menu_fakes.dart';
import 'features/notifications/notifications_fakes.dart' hide FakeDioConsumer;
import 'features/order_chat/order_chat_fakes.dart';
import 'helpers/test_localizations.dart';

/// Renders the chat and offer screens at phone width in both languages and
/// walks through their main actions.
class _ConfigRepository implements AppConfigRepository {
  @override
  AppConfig cachedConfig() => AppConfig.empty;

  @override
  Future<Either<Failure, AppConfig>> fetchConfig() async =>
      const Right<Failure, AppConfig>(AppConfig.empty);
}

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

const int _orderId = 100120;

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  List<BlocProvider<StateStreamableSource<Object?>>> providers =
      const <BlocProvider<StateStreamableSource<Object?>>>[],
}) async {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final TextDirection direction = appLocalizations.isArLocale
      ? TextDirection.rtl
      : TextDirection.ltr;
  final GoRouter router = GoRouter(
    initialLocation: '/home/screen',
    routes: <RouteBase>[
      GoRoute(
        path: '/home',
        builder: (_, __) => const Scaffold(body: Text('home')),
        routes: <RouteBase>[
          GoRoute(path: 'screen', builder: (_, __) => screen),
        ],
      ),
      GoRoute(
        path: AppRoutes.orderChat,
        name: AppRoutes.orderChatName,
        builder: (_, GoRouterState state) =>
            Scaffold(body: Text('chat ${state.pathParameters['id']}')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MultiBlocProvider(
        providers: <BlocProvider<StateStreamableSource<Object?>>>[
          BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
          BlocProvider<AppConfigCubit>(
            create: (_) => AppConfigCubit(repository: _ConfigRepository()),
          ),
          ...providers,
        ],
        child: MaterialApp.router(
          theme: lightTheme,
          routerConfig: router,
          builder: (_, Widget? child) =>
              Directionality(textDirection: direction, child: child!),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpChat(
  WidgetTester tester,
  FakeOrderChatRepository repository, {
  FakeNotificationsRepository? notifications,
}) => _pump(
  tester,
  const OrderChatScreen(orderId: _orderId),
  providers: <BlocProvider<StateStreamableSource<Object?>>>[
    BlocProvider<OrderChatCubit>(
      create: (_) => OrderChatCubit(repository: repository)..load(_orderId),
    ),
    BlocProvider<ChatUnreadCubit>(
      create: (_) => ChatUnreadCubit(
        notifications: notifications ?? FakeNotificationsRepository(),
        orderId: _orderId,
      ),
    ),
  ],
);

Product _withOffer(OfferStatus? status) => Product(
  id: 1,
  name: 'Product 1',
  description: 'Description 1',
  price: 28,
  isActive: true,
  category: burgers,
  offer: ProductOffer(
    discount: 10,
    type: OfferDiscountType.percent,
    startsAt: DateTime(2026, 12, 1, 9),
    endsAt: DateTime(2026, 12, 20, 9),
    status: status,
  ),
);

Future<void> _pumpForm(
  WidgetTester tester,
  FakeCatalogRepository repository,
  Product initial,
) => _pump(
  tester,
  ProductFormScreen(initialProduct: initial),
  providers: <BlocProvider<StateStreamableSource<Object?>>>[
    BlocProvider<ProductFormCubit>(
      create: (_) =>
          ProductFormCubit(repository: repository)..load(productId: 1),
    ),
  ],
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    ServiceLocator.instance
      ..registerLazySingleton<AppSharedPreferences>(
        () => AppSharedPreferencesImpl(instance: prefs),
      )
      ..registerLazySingleton<RealtimeHub>(RealtimeHub.new)
      ..registerLazySingleton<ActiveChat>(ActiveChat.new);
    await registerTestLocalizations();
    await initializeDateFormatting();
  });

  for (final String language in <String>['en', 'ar']) {
    group(language, () {
      setUp(() => appLocalizations.load(locale: Locale(language)));

      testWidgets('chat shows the messages and sends one', (
        WidgetTester tester,
      ) async {
        final FakeOrderChatRepository repository = FakeOrderChatRepository();
        await _pumpChat(tester, repository);
        expect(find.textContaining('Message 2'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'On its way');
        await tester.pump();
        await tester.tap(find.byTooltip(Strings.chatSend));
        await tester.pumpAndSettle();

        expect(repository.sent.single.body, 'On its way');
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          isEmpty,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('a closed chat has no composer', (WidgetTester tester) async {
        final FakeOrderChatRepository repository = FakeOrderChatRepository()
          ..onRead = (_) async =>
              Right<Failure, OrderChatPage>(chatPage(<int>[1], canSend: false));

        await _pumpChat(tester, repository);

        expect(find.text(Strings.chatClosed), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
      });

      testWidgets('the photo menu offers camera and gallery', (
        WidgetTester tester,
      ) async {
        await _pumpChat(tester, FakeOrderChatRepository());

        await tester.tap(find.byTooltip(Strings.chatAttachPhoto));
        await tester.pumpAndSettle();

        expect(find.text(Strings.takePhoto), findsOneWidget);
        expect(find.text(Strings.chooseFromGallery), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('product form shows and deletes the offer', (
        WidgetTester tester,
      ) async {
        final Product initial = _withOffer(OfferStatus.active);
        final FakeCatalogRepository repository = FakeCatalogRepository()
          ..productResult = Right<Failure, Product>(initial);
        await _pumpForm(tester, repository, initial);
        expect(find.text(Strings.offerActive), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _tap(tester, find.text(Strings.deleteOffer));
        await tester.tap(find.text(Strings.deleteOffer).last);
        await tester.pumpAndSettle();

        expect(repository.offerDeletes, <int>[1]);
        expect(find.text(Strings.addOffer), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      for (final OfferStatus status in OfferStatus.values) {
        testWidgets('product card badge: ${status.name}', (
          WidgetTester tester,
        ) async {
          await _pump(
            tester,
            Scaffold(
              body: ProductCard(
                product: _withOffer(status),
                isBusy: false,
                onTap: () {},
                onAvailabilityChanged: (_) {},
                onMoreTap: () {},
              ),
            ),
          );

          final String label = switch (status) {
            OfferStatus.active => Strings.offerActive,
            OfferStatus.scheduled => Strings.offerScheduled,
            OfferStatus.expired => Strings.offerExpired,
          };
          expect(find.text(label), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    });
  }

  group('behavior', () {
    setUp(() => appLocalizations.load(locale: const Locale('en')));

    testWidgets('a realtime message is fetched while the chat is open', (
      WidgetTester tester,
    ) async {
      final FakeOrderChatRepository repository = FakeOrderChatRepository();
      await _pumpChat(tester, repository);
      repository.onRead = (_) async =>
          Right<Failure, OrderChatPage>(chatPage(<int>[3]));

      ServiceLocator.instance<RealtimeHub>().publish(
        RealtimeEvent.fromWire(
          'ssm.order.message.created',
          const <String, dynamic>{
            'message': <String, dynamic>{'id': 3, 'order_id': _orderId},
          },
        )!,
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.textContaining('Message 3'), findsOneWidget);
    });

    testWidgets('the chat counts as showing only while it is open', (
      WidgetTester tester,
    ) async {
      final ActiveChat active = ServiceLocator.instance<ActiveChat>();
      await _pumpChat(tester, FakeOrderChatRepository());
      expect(active.isShowing(_orderId), isTrue);

      await tester.pumpWidget(const SizedBox.shrink());

      expect(active.isShowing(_orderId), isFalse);
    });

    testWidgets('a photo that failed can be retried', (
      WidgetTester tester,
    ) async {
      final FakeOrderChatRepository repository = FakeOrderChatRepository()
        ..onRead = (_) async => Right<Failure, OrderChatPage>(
          OrderChatPage(
            messages: <OrderMessage>[message(77, body: '', hasImage: true)],
            canSend: true,
          ),
        );
      // Decoding needs real async work, and the spinner never settles.
      Future<void> settle() async {
        for (int i = 0; i < 5; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump();
        }
      }

      await _pumpChat(tester, repository);
      await settle();
      expect(find.text(Strings.retry), findsOneWidget);

      repository.imageResult = Right<Failure, Uint8List>(_png);
      await tester.tap(find.text(Strings.retry));
      await settle();

      expect(repository.imageReads, 2);
      expect(find.text(Strings.retry), findsNothing);
      expect(find.byType(ChatPhoto), findsOneWidget);
    });

    testWidgets('the order button shows the unread count and opens the chat', (
      WidgetTester tester,
    ) async {
      final FakeNotificationsRepository notifications =
          FakeNotificationsRepository()
            ..pages[1] = const Right<Failure, NotificationsPage>(
              NotificationsPage(
                items: <AppNotification>[
                  AppNotification(
                    id: 'a',
                    title: '',
                    body: '',
                    kind: NotificationKind.message,
                    type: 'ssm.order.message',
                    orderId: _orderId,
                    isRead: false,
                  ),
                ],
                hasMore: false,
              ),
            );
      await _pump(
        tester,
        const Scaffold(body: OrderChatButton(orderId: _orderId)),
        providers: <BlocProvider<StateStreamableSource<Object?>>>[
          BlocProvider<ChatUnreadCubit>(
            create: (_) =>
                ChatUnreadCubit(notifications: notifications, orderId: _orderId)
                  ..refresh(),
          ),
        ],
      );
      expect(find.text('1'), findsOneWidget);

      await tester.tap(find.text(Strings.chatWithCustomer));
      await tester.pumpAndSettle();

      expect(find.text('chat $_orderId'), findsOneWidget);
    });

    testWidgets('a new offer is saved with the form', (
      WidgetTester tester,
    ) async {
      final FakeCatalogRepository repository = FakeCatalogRepository();
      await _pumpForm(tester, repository, product(1));

      await _tap(tester, find.text(Strings.addOffer));
      final Finder discount = find.byType(TextFormField).last;
      await tester.ensureVisible(discount);
      await tester.enterText(discount, '15');
      await _tap(tester, find.text(Strings.saveChanges));

      expect(repository.offerSaves.single.offer.discount, 15);
    });

    testWidgets('an unsaved offer is dropped without a request', (
      WidgetTester tester,
    ) async {
      final FakeCatalogRepository repository = FakeCatalogRepository();
      await _pumpForm(tester, repository, product(1));
      await _tap(tester, find.text(Strings.addOffer));

      await _tap(tester, find.text(Strings.deleteOffer));

      expect(find.text(Strings.addOffer), findsOneWidget);
      expect(repository.offerDeletes, isEmpty);
    });

    testWidgets('leaving after deleting the offer goes back', (
      WidgetTester tester,
    ) async {
      final Product initial = _withOffer(OfferStatus.expired);
      final FakeCatalogRepository repository = FakeCatalogRepository()
        ..productResult = Right<Failure, Product>(initial);
      await _pumpForm(tester, repository, initial);
      await _tap(tester, find.text(Strings.deleteOffer));
      await tester.tap(find.text(Strings.deleteOffer).last);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(BrandBackButton));
      await tester.pumpAndSettle();

      expect(find.text('home'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('picking a start date and time fills the field', (
      WidgetTester tester,
    ) async {
      await _pumpForm(tester, FakeCatalogRepository(), product(1));
      await _tap(tester, find.text(Strings.addOffer));

      await _tap(tester, find.text(Strings.offerStartsNow));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.text(Strings.offerStartsNow), findsNothing);
      expect(find.byTooltip(Strings.offerClearDate), findsOneWidget);
    });
  });
}
