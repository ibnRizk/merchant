import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Whether a Google Map can be shown on this build.
///
/// On iOS the Maps SDK raises a native exception — closing the app — the
/// moment a map is created without an API key, so the iOS side reports
/// whether it received one (see `AppDelegate.swift`). Android only renders a
/// blank map without a key, so it is always treated as available.
class MapsAvailability {
  MapsAvailability({
    MethodChannel channel = const MethodChannel(channelName),
    bool? isIOS,
  }) : _channel = channel,
       _isIOS = isIOS ?? defaultTargetPlatform == TargetPlatform.iOS;

  static const String channelName = 'ssm_merchant/maps';
  static const String isConfiguredMethod = 'isConfigured';

  final MethodChannel _channel;
  final bool _isIOS;
  Future<bool>? _cached;

  /// Asked once per app run: the key can't change without a rebuild.
  Future<bool> isConfigured() => _cached ??= _query();

  Future<bool> _query() async {
    if (!_isIOS) return true;
    try {
      return await _channel.invokeMethod<bool>(isConfiguredMethod) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      // Unknown means unsafe: showing the map could crash the app.
      return false;
    }
  }
}
