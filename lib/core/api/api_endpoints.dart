/// Central endpoint registry — paths only.
///
/// The host comes from `AppEnv.baseUrl` (see `.env`) and is applied once as
/// `Dio.options.baseUrl`, so never put a full URL here.
abstract class ApiEndpoints {
  // --- Auth (public, no token) ---
  static const String authPrefix = '/auth/vendor';
  static const String login = '$authPrefix/login';
  static const String register = '$authPrefix/register';
  static const String forgotPassword = '$authPrefix/forgot-password';
  static const String verifyToken = '$authPrefix/verify-token';
  static const String resetPassword = '$authPrefix/reset-password';
  static const String storeCategories = '$authPrefix/store-categories';

  // --- Session and profile (token) ---
  static const String vendorProfile = '/vendor/profile';
  static const String vendorLogout = '/vendor/logout';

  /// `GET` reads the availability button, `POST {mode}` sets it
  /// (`open` / `closed` / `schedule`). Replaces the legacy
  /// `/vendor/update-active-status`, whose `is_open: true` now locks the
  /// store open regardless of the working hours.
  static const String availability = '/vendor/availability';
  static const String workingHours = '/vendor/working-hours';
  static const String dashboardStats = '/vendor/dashboard-stats';
  static const String vendorConfig = '/vendor/config';

  /// `DELETE` requests account deletion; an admin completes it.
  static const String vendorAccount = '/vendor/account';

  /// `{merchant: {id}}`: the id the realtime channel is named after.
  static const String sessionValidate = '/vendor/session/validate';

  // --- Push notifications (token) ---
  static const String updateFcmToken = '/vendor/update-fcm-token';

  /// Call before [vendorLogout], while the token still works.
  static const String removeFcmToken = '/vendor/remove-fcm-token';

  // --- Notification inbox (token) ---
  static const String notifications = '/vendor/notifications';
  static const String notificationsUnreadCount = '$notifications/unread-count';
  static const String notificationsReadAll = '$notifications/read-all';
  static String notificationRead(String id) => '$notifications/$id/read';

  // --- Realtime (token) ---
  /// Signs a Pusher private-channel subscription. Not under `/vendor`.
  static const String broadcastingAuth = '/broadcasting/auth';

  // --- Onboarding (token, works while pending) ---
  static const String onboardingStatus = '/vendor/onboarding-status';

  // --- Catalog (approved) ---
  static const String catalogMetadata = '/vendor/catalog/metadata';
  static const String catalogItems = '/vendor/catalog/items';
  static String catalogItem(int id) => '$catalogItems/$id';
  static String catalogItemStatus(int id) => '$catalogItems/$id/status';
  static String catalogItemOptions(int id) => '$catalogItems/$id/options';

  /// `PUT` adds or replaces the item's offer, `DELETE` removes it.
  static String catalogItemOffer(int id) => '$catalogItems/$id/offer';

  // --- Wallet & analytics (approved) ---
  static const String wallet = '/vendor/wallet';
  static const String withdrawRequests = '/vendor/withdraw-requests';
  static const String analytics = '/vendor/analytics';

  // --- Pharmacy requests (approved pharmacy stores) ---
  static const String pharmacyRequests = '/vendor/pharmacy-requests';
  static String pharmacyRequest(int id) => '$pharmacyRequests/$id';
  static String pharmacyPrescription(int id) =>
      '$pharmacyRequests/$id/prescription';
  static String pharmacyQuote(int id) => '$pharmacyRequests/$id/quote';
  static String pharmacyReject(int id) => '$pharmacyRequests/$id/reject';

  // --- Store requests (approved stores whose category orders by request) ---
  static const String storeRequests = '/vendor/store-requests';
  static String storeRequest(int id) => '$storeRequests/$id';

  /// By the image's own `id`: a position (`/images/0`) answers 404.
  static String storeRequestImage(int requestId, int imageId) =>
      '$storeRequests/$requestId/images/$imageId';
  static String storeRequestPrice(int id) => '$storeRequests/$id/price';
  static String storeRequestReject(int id) => '$storeRequests/$id/reject';

  // --- Orders (approved) ---
  static const String currentOrders = '/vendor/current-orders';
  static const String completedOrders = '/vendor/completed-orders';
  static const String orderSummary = '/vendor/order';
  static const String orderLines = '/vendor/order-details';

  /// [command] is `accept`, `reject`, `start-preparing`,
  /// `ready-for-pickup`, `cancel` or `retry-dispatch`.
  static String orderCommand(int id, String command) =>
      '/vendor/orders/$id/$command';

  /// Only valid while the order is `assignment_failed`.
  static String retryDispatch(int id) => '/vendor/orders/$id/retry-dispatch';

  /// The order's chat with the customer: `GET` reads, `POST` sends.
  static String orderMessages(int orderId) =>
      '/vendor/orders/$orderId/messages';
  static String orderMessageImage(int orderId, int messageId) =>
      '${orderMessages(orderId)}/$messageId/image';
}
