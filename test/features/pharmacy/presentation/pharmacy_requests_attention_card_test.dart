import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/config/themes/app_theme.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/core/realtime/realtime_hub.dart';
import 'package:ssm_merchant/core/utils/values/strings.dart';
import 'package:ssm_merchant/features/pharmacy/domain/entities/pharmacy_request.dart';
import 'package:ssm_merchant/features/pharmacy/presentation/cubit/requests/pharmacy_requests_cubit.dart';
import 'package:ssm_merchant/features/pharmacy/presentation/widgets/pharmacy_requests_attention_card.dart';

import 'package:ssm_merchant/injection_container.dart';

import '../../../helpers/test_localizations.dart';
import '../pharmacy_fakes.dart';

void main() {
  setUpAll(() async {
    if (!ServiceLocator.instance.isRegistered<RealtimeHub>()) {
      ServiceLocator.instance.registerLazySingleton<RealtimeHub>(
        RealtimeHub.new,
      );
    }
    await registerTestLocalizations();
  });

  late FakePharmacyRepository repository;
  late PharmacyRequestsCubit cubit;
  int opened = 0;

  setUp(() {
    repository = FakePharmacyRepository();
    cubit = PharmacyRequestsCubit(repository: repository);
    opened = 0;
  });

  tearDown(() => cubit.close());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: BlocProvider<PharmacyRequestsCubit>.value(
            value: cubit,
            child: PharmacyRequestsAttentionCard(onOpen: () => opened++),
          ),
        ),
      ),
    ),
  );

  testWidgets('shows the count of requests waiting for a price', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    await tester.pump();

    // The fake holds two new requests.
    expect(find.text('2'), findsOneWidget);
    expect(find.text('2 ${Strings.pharmacyWaitingForPrice}'), findsOneWidget);
  });

  testWidgets('has no badge when nothing is waiting', (
    WidgetTester tester,
  ) async {
    repository.requestsResult = Right(<PharmacyRequest>[
      aRequest(1, status: PharmacyRequestStatus.quoted),
    ]);

    await pump(tester);
    await tester.pump();

    expect(find.text(Strings.pharmacyShortcutSubtitle), findsOneWidget);
    expect(find.text('1'), findsNothing);
  });

  testWidgets('stays tappable when loading the requests failed', (
    WidgetTester tester,
  ) async {
    repository.requestsResult = const Left(NetworkFailure(message: 'offline'));

    await pump(tester);
    await tester.pump();
    await tester.tap(find.text(Strings.view));

    expect(opened, 1);
    expect(find.text(Strings.pharmacyRequestsTitle), findsOneWidget);
  });
}
