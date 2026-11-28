import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ssm_merchant/config/themes/app_theme.dart';
import 'package:ssm_merchant/core/services/location/device_location_service.dart';
import 'package:ssm_merchant/core/services/maps/maps_availability.dart';
import 'package:ssm_merchant/core/utils/values/strings.dart';
import 'package:ssm_merchant/features/auth/presentation/pages/location_picker_screen.dart';

class _FakeMapsAvailability implements MapsAvailability {
  _FakeMapsAvailability(this._result);

  final Future<bool> _result;

  @override
  Future<bool> isConfigured() => _result;
}

class _UnusedLocationService implements DeviceLocationService {
  @override
  Future<DeviceLocationResult> currentLocation() =>
      throw UnimplementedError();

  @override
  Future<bool> openAppSettings() => throw UnimplementedError();

  @override
  Future<bool> openLocationSettings() => throw UnimplementedError();
}

/// Hosts the picker on top of a home route so popping is observable.
Future<List<Object?>> _pumpPicker(
  WidgetTester tester,
  Future<bool> mapsConfigured,
) async {
  final List<Object?> popped = <Object?>[];
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (BuildContext context, _) => Scaffold(
          body: TextButton(
            onPressed: () async =>
                popped.add(await context.push<LatLng>('/picker')),
            child: const Text('open'),
          ),
        ),
      ),
      GoRoute(
        path: '/picker',
        builder: (_, __) => LocationPickerScreen(
          locationService: _UnusedLocationService(),
          mapsAvailability: _FakeMapsAvailability(mapsConfigured),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) =>
          MaterialApp.router(theme: lightTheme, routerConfig: router),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  return popped;
}

void main() {
  testWidgets('does not build the map while the API key check runs', (
    WidgetTester tester,
  ) async {
    await _pumpPicker(tester, Completer<bool>().future);

    expect(find.byType(GoogleMap), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsWidgets);
  });

  testWidgets('shows a fallback instead of the map without an API key', (
    WidgetTester tester,
  ) async {
    await _pumpPicker(tester, Future<bool>.value(false));
    await tester.pumpAndSettle();

    expect(find.byType(GoogleMap), findsNothing);
    expect(find.text(Strings.mapUnavailable), findsOneWidget);
    expect(find.text(Strings.confirmLocation), findsNothing);
  });

  testWidgets('leaves without a location when the map is unavailable', (
    WidgetTester tester,
  ) async {
    final List<Object?> popped = await _pumpPicker(
      tester,
      Future<bool>.value(false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(Strings.cancel));
    await tester.pumpAndSettle();

    expect(popped, <Object?>[null]);
  });
}
