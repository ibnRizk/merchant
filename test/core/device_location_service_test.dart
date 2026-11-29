import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:ssm_merchant/core/services/location/device_location_service.dart';

Position _position(double latitude, double longitude) => Position(
  latitude: latitude,
  longitude: longitude,
  timestamp: DateTime.utc(2026),
  accuracy: 5,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

/// Scripted stand-in for the platform plugin; records what was asked.
class _FakeGeolocator extends Fake implements GeolocatorPlatform {
  bool serviceEnabled = true;
  LocationPermission permission = LocationPermission.whileInUse;
  LocationPermission permissionAfterRequest = LocationPermission.whileInUse;
  Future<Position> Function() currentPosition = () async =>
      _position(30.0444, 31.2357);
  Position? lastKnown;
  Object? checkPermissionError;

  int requestPermissionCalls = 0;
  int getCurrentPositionCalls = 0;
  bool openedLocationSettings = false;
  bool openedAppSettings = false;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async {
    final Object? error = checkPermissionError;
    if (error != null) throw error;
    return permission;
  }

  @override
  Future<LocationPermission> requestPermission() async {
    requestPermissionCalls++;
    return permissionAfterRequest;
  }

  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) {
    getCurrentPositionCalls++;
    return currentPosition();
  }

  @override
  Future<Position?> getLastKnownPosition({
    bool forceLocationManager = false,
  }) async => lastKnown;

  @override
  Future<bool> openLocationSettings() async => openedLocationSettings = true;

  @override
  Future<bool> openAppSettings() async => openedAppSettings = true;
}

void main() {
  late _FakeGeolocator platform;
  late GeolocatorDeviceLocationService service;

  setUp(() {
    platform = _FakeGeolocator();
    service = GeolocatorDeviceLocationService(platform: platform);
  });

  group('currentLocation', () {
    test('returns the position when permission is already granted', () async {
      final DeviceLocationResult result = await service.currentLocation();

      expect(
        result,
        isA<DeviceLocationFound>()
            .having((DeviceLocationFound r) => r.latitude, 'lat', 30.0444)
            .having((DeviceLocationFound r) => r.longitude, 'lng', 31.2357),
      );
    });

    test('does not prompt when permission is already granted', () async {
      await service.currentLocation();

      expect(platform.requestPermissionCalls, 0);
    });

    test('reports the service as disabled without prompting', () async {
      platform.serviceEnabled = false;

      final DeviceLocationResult result = await service.currentLocation();

      expect(result, isA<DeviceLocationServiceDisabled>());
      expect(platform.requestPermissionCalls, 0);
    });

    test('prompts once when permission was not decided yet', () async {
      platform.permission = LocationPermission.denied;

      final DeviceLocationResult result = await service.currentLocation();

      expect(platform.requestPermissionCalls, 1);
      expect(result, isA<DeviceLocationFound>());
    });

    test('reports denied when the prompt is declined', () async {
      platform
        ..permission = LocationPermission.denied
        ..permissionAfterRequest = LocationPermission.denied;

      final DeviceLocationResult result = await service.currentLocation();

      expect(result, isA<DeviceLocationPermissionDenied>());
      expect(platform.getCurrentPositionCalls, 0);
    });

    test('reports denied forever without prompting', () async {
      platform.permission = LocationPermission.deniedForever;

      final DeviceLocationResult result = await service.currentLocation();

      expect(result, isA<DeviceLocationPermissionDeniedForever>());
      expect(platform.requestPermissionCalls, 0);
    });

    test('reports denied forever when chosen in the prompt', () async {
      platform
        ..permission = LocationPermission.denied
        ..permissionAfterRequest = LocationPermission.deniedForever;

      final DeviceLocationResult result = await service.currentLocation();

      expect(result, isA<DeviceLocationPermissionDeniedForever>());
    });

    test('reports unavailable when permission is undeterminable', () async {
      platform.permission = LocationPermission.unableToDetermine;

      final DeviceLocationResult result = await service.currentLocation();

      expect(result, isA<DeviceLocationUnavailable>());
    });

    test('falls back to the last known position on timeout', () async {
      service = GeolocatorDeviceLocationService(
        platform: platform,
        timeLimit: Duration.zero,
      );
      platform.currentPosition = () => Completer<Position>().future;
      platform.lastKnown = _position(31.03, 31.385);

      final DeviceLocationResult result = await service.currentLocation();

      expect(
        result,
        isA<DeviceLocationFound>().having(
          (DeviceLocationFound r) => r.latitude,
          'lat',
          31.03,
        ),
      );
    });

    test('reports unavailable on timeout with no last known position',
        () async {
      service = GeolocatorDeviceLocationService(
        platform: platform,
        timeLimit: Duration.zero,
      );
      platform.currentPosition = () => Completer<Position>().future;

      final DeviceLocationResult result = await service.currentLocation();

      expect(result, isA<DeviceLocationUnavailable>());
    });

    test('maps a missing Info.plist permission key to unavailable', () async {
      platform.checkPermissionError = const PermissionDefinitionsNotFoundException(
        'NSLocationWhenInUseUsageDescription missing',
      );

      final DeviceLocationResult result = await service.currentLocation();

      expect(result, isA<DeviceLocationUnavailable>());
    });

    test('maps PermissionDeniedException to denied', () async {
      platform.currentPosition = () async =>
          throw const PermissionDeniedException('denied');

      final DeviceLocationResult result = await service.currentLocation();

      expect(result, isA<DeviceLocationPermissionDenied>());
    });

    test('maps LocationServiceDisabledException to service disabled',
        () async {
      platform.currentPosition = () async =>
          throw const LocationServiceDisabledException();

      final DeviceLocationResult result = await service.currentLocation();

      expect(result, isA<DeviceLocationServiceDisabled>());
    });

    test('never throws on an unexpected platform error', () async {
      platform.currentPosition = () async => throw StateError('boom');

      final DeviceLocationResult result = await service.currentLocation();

      expect(result, isA<DeviceLocationUnavailable>());
    });
  });

  group('settings', () {
    test('openLocationSettings delegates to the platform', () async {
      expect(await service.openLocationSettings(), isTrue);
      expect(platform.openedLocationSettings, isTrue);
    });

    test('openAppSettings delegates to the platform', () async {
      expect(await service.openAppSettings(), isTrue);
      expect(platform.openedAppSettings, isTrue);
    });
  });
}
