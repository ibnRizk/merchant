import Flutter
import GoogleMaps
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let mapsConfigured = Self.provideGoogleMapsKey()
    // Lets flutter_local_notifications show notifications while the app is
    // in the foreground and receive their taps.
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    GeneratedPluginRegistrant.register(with: self)
    registerMapsChannel(mapsConfigured: mapsConfigured)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// The key comes from the git-ignored ios/Flutter/Secrets.xcconfig via
  /// Info.plist. Without that file the build setting is empty (or, in some
  /// setups, left as the literal "$(GOOGLE_MAPS_API_KEY)").
  private static func provideGoogleMapsKey() -> Bool {
    guard let apiKey = Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String
    else { return false }
    let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !key.isEmpty, !key.hasPrefix("$(") else {
      NSLog("GOOGLE_MAPS_API_KEY is missing: add it to ios/Flutter/Secrets.xcconfig. The map is disabled.")
      return false
    }
    GMSServices.provideAPIKey(key)
    return true
  }

  /// The Maps SDK throws an uncatchable native exception — closing the app —
  /// when a map is created before `provideAPIKey`. Dart asks this channel
  /// first and shows a fallback instead (lib/core/services/maps/).
  private func registerMapsChannel(mapsConfigured: Bool) {
    guard let registrar = registrar(forPlugin: "SSMMapsAvailability") else { return }
    let channel = FlutterMethodChannel(
      name: "ssm_merchant/maps",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      if call.method == "isConfigured" {
        result(mapsConfigured)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
