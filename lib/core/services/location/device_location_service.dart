import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// What asking the device for its position ended in.
sealed class DeviceLocationResult {
  const DeviceLocationResult();
}

final class DeviceLocationFound extends DeviceLocationResult {
  const DeviceLocationFound({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

/// Location Services are switched off for the whole device.
final class DeviceLocationServiceDisabled extends DeviceLocationResult {
  const DeviceLocationServiceDisabled();
}

/// The user declined the prompt; asking again shows it again.
final class DeviceLocationPermissionDenied extends DeviceLocationResult {
  const DeviceLocationPermissionDenied();
}

/// The OS won't prompt any more; only the app's Settings page can grant it.
final class DeviceLocationPermissionDeniedForever extends DeviceLocationResult {
  const DeviceLocationPermissionDeniedForever();
}

/// Permission is granted but no fix arrived (timeout, no signal, OS error).
final class DeviceLocationUnavailable extends DeviceLocationResult {
  const DeviceLocationUnavailable();
}

/// The device's current position, with the permission flow handled.
///
/// Never throws: every platform failure is mapped to a [DeviceLocationResult].
abstract class DeviceLocationService {
  Future<DeviceLocationResult> currentLocation();

  Future<bool> openLocationSettings();

  Future<bool> openAppSettings();
}

class GeolocatorDeviceLocationService implements DeviceLocationService {
  GeolocatorDeviceLocationService({
    GeolocatorPlatform? platform,
    this.timeLimit = const Duration(seconds: 15),
  }) : _platformOverride = platform;

  final GeolocatorPlatform? _platformOverride;

  /// How long to wait for a fresh fix before falling back to the last known
  /// position. Without it iOS can wait indefinitely indoors.
  final Duration timeLimit;

  // Resolved lazily: plugins register their platform instance at startup.
  GeolocatorPlatform get _platform =>
      _platformOverride ?? GeolocatorPlatform.instance;

  @override
  Future<DeviceLocationResult> currentLocation() async {
    try {
      if (!await _platform.isLocationServiceEnabled()) {
        return const DeviceLocationServiceDisabled();
      }

      LocationPermission permission = await _platform.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await _platform.requestPermission();
      }

      switch (permission) {
        case LocationPermission.denied:
          return const DeviceLocationPermissionDenied();
        case LocationPermission.deniedForever:
          return const DeviceLocationPermissionDeniedForever();
        case LocationPermission.unableToDetermine:
          return const DeviceLocationUnavailable();
        case LocationPermission.whileInUse:
        case LocationPermission.always:
          break;
      }

      return _toResult(await _freshOrLastKnownPosition());
    } on PermissionDeniedException {
      return const DeviceLocationPermissionDenied();
    } on LocationServiceDisabledException {
      return const DeviceLocationServiceDisabled();
    } catch (_) {
      return const DeviceLocationUnavailable();
    }
  }

  Future<Position?> _freshOrLastKnownPosition() async {
    try {
      return await _platform.getCurrentPosition().timeout(timeLimit);
    } on TimeoutException {
      return _platform.getLastKnownPosition();
    }
  }

  DeviceLocationResult _toResult(Position? position) => position == null
      ? const DeviceLocationUnavailable()
      : DeviceLocationFound(
          latitude: position.latitude,
          longitude: position.longitude,
        );

  @override
  Future<bool> openLocationSettings() async {
    try {
      return await _platform.openLocationSettings();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> openAppSettings() async {
    try {
      return await _platform.openAppSettings();
    } catch (_) {
      return false;
    }
  }
}
