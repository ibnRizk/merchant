import 'package:equatable/equatable.dart';

/// Where a customer's request stands, as the merchant sees it.
///
/// The server reports the customer's answers as `rejected` with a
/// `rejection_reason`; they are told apart here, so the merchant sees who
/// closed the request.
enum StoreRequestStatus {
  /// New: waiting for the store's price.
  pending,

  /// Priced; waiting for the customer to accept or decline.
  quoted,

  /// The customer accepted: it became a cash order on `current-orders`.
  converted,

  /// The store declined it.
  rejected,

  /// The customer declined the price.
  declined,

  /// The customer cancelled before it was priced.
  cancelled,

  /// The price ran out before the customer answered.
  expired,
  unknown;

  static StoreRequestStatus fromApi(String? status, {String? rejectionReason}) {
    final String reason = (rejectionReason ?? '').trim().toLowerCase();
    return switch (status?.trim().toLowerCase()) {
      'pending' || 'submitted' => pending,
      'quoted' || 'priced' => quoted,
      'accepted' || 'converted' || 'ordered' => converted,
      'declined' => declined,
      'cancelled' || 'canceled' => cancelled,
      'expired' => expired,
      'rejected' => switch (reason) {
        'customer_cancelled' || 'customer_canceled' => cancelled,
        'customer_declined' ||
        'customer_rejected' ||
        'quote_rejected' ||
        'quote_declined' => declined,
        'quote_expired' || 'expired' => expired,
        _ => rejected,
      },
      _ => unknown,
    };
  }

  /// Still waiting for the store's price: what the merchant has to act on.
  bool get awaitsPrice => this == pending;

  /// Only a new request is priced; the server answers 422
  /// `store_request_quote_not_actionable` otherwise.
  bool get canQuote => this == pending;

  /// The store can decline until the customer has answered.
  bool get canReject => this == pending || this == quoted;

  /// Nothing more will happen to it.
  bool get isClosed => !canReject;
}

/// Why a price can't be sent.
enum StoreQuoteError { invalidAmount, missingSummary, invalidValidity }

/// The price a store sends for a request.
class StoreRequestQuote extends Equatable {
  static const int defaultValidMinutes = 60;
  static const int maxValidMinutes = 1440;

  /// The items only, in the store currency; the server adds the delivery fee.
  final double itemsAmount;

  /// What is included, e.g. "2 milk, 1 bread".
  final String summary;

  /// Optional note to the customer (substitutions, availability...).
  final String merchantNote;

  /// How long the customer has to accept, 1–1440 minutes.
  final int validMinutes;

  const StoreRequestQuote({
    required this.itemsAmount,
    required this.summary,
    this.merchantNote = '',
    this.validMinutes = defaultValidMinutes,
  });

  StoreQuoteError? get validationError {
    if (itemsAmount <= 0) return StoreQuoteError.invalidAmount;
    if (summary.trim().isEmpty) return StoreQuoteError.missingSummary;
    if (validMinutes < 1 || validMinutes > maxValidMinutes) {
      return StoreQuoteError.invalidValidity;
    }
    return null;
  }

  @override
  List<Object?> get props => [itemsAmount, summary, merchantNote, validMinutes];
}

/// A photo the customer attached. Private: fetched with the merchant's
/// session, by [url] or [id], never by its position in the list.
class StoreRequestImage extends Equatable {
  final int id;
  final String filename;
  final String url;

  const StoreRequestImage({
    required this.id,
    this.filename = '',
    this.url = '',
  });

  /// Tells images apart even when the server sent no id.
  String get key => id > 0 ? 'id:$id' : 'url:$url';

  @override
  List<Object?> get props => [id, filename, url];
}

/// A customer's request to a store that orders by request (a supermarket,
/// for example): free text and/or photos, priced by the store.
class StoreRequest extends Equatable {
  final int id;
  final StoreRequestStatus status;
  final String customerName;
  final String customerPhone;

  /// What the customer wrote.
  final String requestText;

  /// Sent on the list; the details carry the [images] themselves.
  final int imagesCount;
  final List<StoreRequestImage> images;
  final String deliveryAddress;
  final String deliveryNote;
  final double? latitude;
  final double? longitude;

  /// Set by the server from the distance; `null` when it sent none.
  final double? deliveryFee;

  /// The last price sent, if any.
  final StoreRequestQuote? quote;
  final DateTime? quoteExpiresAt;

  /// Items + delivery as the server computed it; `null` before a price.
  final double? totalAmount;
  final String currency;

  /// The cash order the request became once the customer accepted.
  final int? orderId;

  /// As the server sent it: a code (`customer_cancelled`) or readable text.
  final String rejectionReason;
  final DateTime? submittedAt;
  final DateTime? quotedAt;

  const StoreRequest({
    required this.id,
    required this.status,
    this.customerName = '',
    this.customerPhone = '',
    this.requestText = '',
    this.imagesCount = 0,
    this.images = const <StoreRequestImage>[],
    this.deliveryAddress = '',
    this.deliveryNote = '',
    this.latitude,
    this.longitude,
    this.deliveryFee,
    this.quote,
    this.quoteExpiresAt,
    this.totalAmount,
    this.currency = '',
    this.orderId,
    this.rejectionReason = '',
    this.submittedAt,
    this.quotedAt,
  });

  /// What the customer is asked to pay: the server's total, else the price
  /// plus the delivery fee. `null` until both parts are known.
  double? get customerTotal {
    final double? total = totalAmount;
    if (total != null) return total;
    final StoreRequestQuote? price = quote;
    final double? fee = deliveryFee;
    return price == null || fee == null ? null : price.itemsAmount + fee;
  }

  bool get hasLocation {
    final double? lat = latitude;
    final double? lng = longitude;
    return lat != null && lng != null && (lat != 0 || lng != 0);
  }

  /// A price is out but the customer can no longer accept it.
  bool isQuoteExpired(DateTime now) {
    final DateTime? expiresAt = quoteExpiresAt;
    return status == StoreRequestStatus.quoted &&
        expiresAt != null &&
        now.isAfter(expiresAt);
  }

  /// A rejection reason readable by people; codes such as
  /// `customer_cancelled` are already told by [status].
  String get readableRejectionReason =>
      RegExp(r'^[a-z0-9_\-]+$').hasMatch(rejectionReason)
      ? ''
      : rejectionReason;

  /// This request after the server accepted [quote] at [at]. The old total
  /// belonged to the old price, so it is dropped and [customerTotal]
  /// recomputes it.
  StoreRequest quoted(StoreRequestQuote quote, {required DateTime at}) =>
      _copy(
        status: StoreRequestStatus.quoted,
        quote: quote,
        totalAmount: null,
        quotedAt: at,
        quoteExpiresAt: at.add(Duration(minutes: quote.validMinutes)),
      );

  /// This request after the server accepted the store's rejection.
  StoreRequest rejected({String reason = ''}) => _copy(
    status: StoreRequestStatus.rejected,
    quote: quote,
    totalAmount: totalAmount,
    quotedAt: quotedAt,
    quoteExpiresAt: quoteExpiresAt,
    rejectionReason: reason.trim(),
  );

  /// The list and command responses may leave out the photos the details
  /// listed; this request with [previous]'s photos in that case.
  StoreRequest keepingImagesOf(StoreRequest previous) =>
      images.isNotEmpty || previous.images.isEmpty
      ? this
      : _copy(
          status: status,
          quote: quote,
          totalAmount: totalAmount,
          quotedAt: quotedAt,
          quoteExpiresAt: quoteExpiresAt,
          images: previous.images,
        );

  StoreRequest _copy({
    required StoreRequestStatus status,
    required StoreRequestQuote? quote,
    required double? totalAmount,
    required DateTime? quotedAt,
    required DateTime? quoteExpiresAt,
    String? rejectionReason,
    List<StoreRequestImage>? images,
  }) => StoreRequest(
    id: id,
    status: status,
    customerName: customerName,
    customerPhone: customerPhone,
    requestText: requestText,
    imagesCount: images == null ? imagesCount : images.length,
    images: images ?? this.images,
    deliveryAddress: deliveryAddress,
    deliveryNote: deliveryNote,
    latitude: latitude,
    longitude: longitude,
    deliveryFee: deliveryFee,
    quote: quote,
    quoteExpiresAt: quoteExpiresAt,
    totalAmount: totalAmount,
    currency: currency,
    orderId: orderId,
    rejectionReason: rejectionReason ?? this.rejectionReason,
    submittedAt: submittedAt,
    quotedAt: quotedAt,
  );

  @override
  List<Object?> get props => [
    id,
    status,
    customerName,
    customerPhone,
    requestText,
    imagesCount,
    images,
    deliveryAddress,
    deliveryNote,
    latitude,
    longitude,
    deliveryFee,
    quote,
    quoteExpiresAt,
    totalAmount,
    currency,
    orderId,
    rejectionReason,
    submittedAt,
    quotedAt,
  ];
}

/// One page of `GET /vendor/store-requests`, newest first.
class StoreRequestsPage extends Equatable {
  final List<StoreRequest> requests;
  final int page;
  final int limit;
  final int totalSize;

  const StoreRequestsPage({
    required this.requests,
    required this.page,
    required this.limit,
    required this.totalSize,
  });

  bool get hasMore => page * limit < totalSize;

  @override
  List<Object?> get props => [requests, page, limit, totalSize];
}
