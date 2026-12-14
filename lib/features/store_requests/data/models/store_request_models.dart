import '../../../../core/api/api_endpoints.dart';
import '../../../../core/utils/json_values.dart';
import '../../domain/entities/store_request.dart';

/// Parses a request from the list, details and command responses
/// (`store_requests[]` / `store_request`).
class StoreRequestModel extends StoreRequest {
  const StoreRequestModel({
    required super.id,
    required super.status,
    super.customerName,
    super.customerPhone,
    super.requestText,
    super.imagesCount,
    super.images,
    super.deliveryAddress,
    super.deliveryNote,
    super.latitude,
    super.longitude,
    super.deliveryFee,
    super.quote,
    super.quoteExpiresAt,
    super.totalAmount,
    super.currency,
    super.orderId,
    super.rejectionReason,
    super.submittedAt,
    super.quotedAt,
  });

  factory StoreRequestModel.fromJson(Map<String, dynamic> json) {
    final dynamic customer = json['customer'];
    final String customerName = customer is Map
        ? <String>[
            jsonText(customer['name']),
            <String>[
              jsonText(customer['f_name']),
              jsonText(customer['l_name']),
            ].where((String part) => part.isNotEmpty).join(' '),
          ].firstWhere((String name) => name.isNotEmpty, orElse: () => '')
        : jsonText(json['customer_name']);

    // `delivery_address` is text on this API; a map is tolerated.
    final dynamic address = json['delivery_address'];
    final Map<dynamic, dynamic>? addressMap = address is Map ? address : null;

    final List<StoreRequestImage> images = <StoreRequestImage>[
      for (final Map<String, dynamic> image in jsonMaps(json['images']))
        StoreRequestImage(
          id: jsonInt(image['id']),
          filename: jsonText(image['filename']),
          url: jsonText(image['url']),
        ),
    ];

    final double? itemsAmount = _amount(json['items_amount']);
    final dynamic order = json['order'];
    final int orderId = jsonInt(
      json['order_id'] ?? (order is Map ? order['id'] : null),
      fallback: -1,
    );
    final String rejectionReason = jsonText(json['rejection_reason']);

    return StoreRequestModel(
      id: jsonInt(json['id']),
      status: StoreRequestStatus.fromApi(
        jsonText(json['status']),
        rejectionReason: rejectionReason,
      ),
      customerName: customerName,
      customerPhone: customer is Map ? jsonText(customer['phone']) : '',
      requestText: jsonText(json['request_text']),
      imagesCount: jsonInt(json['images_count'], fallback: images.length),
      images: images,
      deliveryAddress: addressMap == null
          ? jsonText(address)
          : jsonText(addressMap['address']),
      deliveryNote: jsonText(json['delivery_note']),
      latitude: _amount(json['latitude'] ?? addressMap?['latitude']),
      longitude: _amount(json['longitude'] ?? addressMap?['longitude']),
      // `null` (not 0) when missing: a missing fee must not read as free.
      deliveryFee: _amount(json['delivery_fee']),
      quote: itemsAmount == null
          ? null
          : StoreRequestQuote(
              itemsAmount: itemsAmount,
              summary: jsonText(json['quote_summary']),
              merchantNote: jsonText(json['merchant_note']),
            ),
      quoteExpiresAt: _time(json['quote_expires_at']),
      totalAmount: _amount(json['total_amount']),
      currency: jsonText(json['currency']),
      orderId: orderId > 0 ? orderId : null,
      rejectionReason: rejectionReason,
      submittedAt: _time(json['submitted_at'] ?? json['created_at']),
      quotedAt: _time(json['quoted_at']),
    );
  }

  static double? _amount(dynamic value) =>
      value == null ? null : double.tryParse('$value');

  static DateTime? _time(dynamic value) =>
      DateTime.tryParse(jsonText(value))?.toLocal();
}

/// `{total_size, limit, offset, store_requests: [...]}`; `offset` is the
/// page number. A bare list is tolerated.
StoreRequestsPage parseStoreRequestsPage(
  dynamic response, {
  required int page,
  required int limit,
}) {
  final List<StoreRequest> requests = <StoreRequest>[
    for (final Map<String, dynamic> item in jsonMaps(
      response is Map ? response['store_requests'] : response,
    ))
      StoreRequestModel.fromJson(item),
  ];
  return StoreRequestsPage(
    requests: requests,
    page: response is Map ? jsonInt(response['offset'], fallback: page) : page,
    limit: response is Map
        ? jsonInt(response['limit'], fallback: limit)
        : limit,
    totalSize: response is Map
        ? jsonInt(response['total_size'], fallback: requests.length)
        : requests.length,
  );
}

extension StoreRequestQuoteBody on StoreRequestQuote {
  /// `POST /vendor/store-requests/{id}/price`.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'items_amount': itemsAmount,
    'quote_summary': summary.trim(),
    if (merchantNote.trim().isNotEmpty) 'merchant_note': merchantNote.trim(),
    'quote_valid_minutes': validMinutes,
  };
}

/// `POST /vendor/store-requests/{id}/reject`: `reason` is optional.
Map<String, dynamic> storeRequestRejectBody(String reason) => <String, dynamic>{
  if (reason.trim().isNotEmpty) 'reason': reason.trim(),
};

/// The path to fetch [image] of request [requestId] through the API client
/// (which adds the merchant's headers), or `null` when it can't be fetched.
///
/// The server's `url` is used when it points at the API itself
/// ([baseUrl]); a URL on any other host is never sent the session token,
/// and the image's `id` builds the path instead. The image's position in
/// the list is never used: `/images/0` answers 404.
String? storeRequestImagePath(
  int requestId,
  StoreRequestImage image, {
  required String baseUrl,
}) {
  final Uri? base = Uri.tryParse(baseUrl);
  final Uri? target = Uri.tryParse(image.url.trim());
  if (base != null &&
      base.host.isNotEmpty &&
      target != null &&
      target.scheme == base.scheme &&
      target.host == base.host &&
      target.port == base.port) {
    final String basePath = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    if (target.path.startsWith('$basePath/')) {
      final String path = target.path.substring(basePath.length);
      return target.hasQuery ? '$path?${target.query}' : path;
    }
  }
  if (image.id > 0) return ApiEndpoints.storeRequestImage(requestId, image.id);
  return null;
}
