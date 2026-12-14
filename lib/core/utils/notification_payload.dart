import 'dart:convert' show jsonDecode;

import 'json_values.dart';

/// Reads what a notification is about from any of its shapes: an inbox
/// item, an FCM `data` block (all strings, nested maps sent as JSON text)
/// or a realtime event. Each field is looked up at the top level first,
/// then inside `data` and `payload` (two levels deep).
class NotificationPayload {
  /// Lookup order: the outer map wins over what it wraps.
  final List<Map<String, dynamic>> _layers;

  NotificationPayload(Map<String, dynamic>? raw)
    : _layers = raw == null ? const [] : _layersOf(raw, depth: 0);

  /// The notification type, e.g. `ssm.pharmacy.quote_accepted`; `''` when
  /// none was sent.
  String get type => _text(const <String>['type', 'event', 'kind']);

  /// Any `ssm.pharmacy.*` event.
  bool get isPharmacy => type.toLowerCase().contains('pharmacy');

  /// What `entity_id` points at (`order`, `pharmacy_request`...), lowercased;
  /// `''` when the payload has no `entity_type`.
  String get entityType =>
      _text(const <String>['entity_type', 'entityType']).toLowerCase();

  int? get _entityId => _id(const <String>['entity_id', 'entityId']);

  int? get orderId =>
      _id(const <String>['order_id', 'orderId']) ??
      _nestedId('order') ??
      (entityType == 'order' ? _entityId : null);

  /// The pharmacy request the notification is about. A bare `request_id` is
  /// only trusted on a pharmacy notification, where it can mean nothing
  /// else.
  int? get pharmacyRequestId =>
      _id(const <String>['pharmacy_request_id', 'pharmacyRequestId']) ??
      _nestedId('pharmacy_request') ??
      (entityType.contains('pharmacy') ? _entityId : null) ??
      (isPharmacy ? _id(const <String>['request_id', 'requestId']) : null);

  String _text(List<String> keys) {
    for (final Map<String, dynamic> layer in _layers) {
      for (final String key in keys) {
        final String value = jsonText(layer[key]);
        if (value.isNotEmpty) return value;
      }
    }
    return '';
  }

  int? _id(List<String> keys) {
    for (final Map<String, dynamic> layer in _layers) {
      for (final String key in keys) {
        final int id = jsonInt(layer[key], fallback: -1);
        if (id > 0) return id;
      }
    }
    return null;
  }

  /// `{key: {id}}`, e.g. `{order: {id: 5}}`.
  int? _nestedId(String key) {
    for (final Map<String, dynamic> layer in _layers) {
      final Map<String, dynamic>? nested = _mapOf(layer[key]);
      final int id = jsonInt(nested?['id'], fallback: -1);
      if (id > 0) return id;
    }
    return null;
  }

  static List<Map<String, dynamic>> _layersOf(
    Map<String, dynamic> map, {
    required int depth,
  }) => <Map<String, dynamic>>[
    map,
    if (depth < 2)
      for (final String key in const <String>['data', 'payload'])
        if (_mapOf(map[key]) case final Map<String, dynamic> inner)
          ..._layersOf(inner, depth: depth + 1),
  ];

  /// A map, or JSON text of one (FCM flattens nested values to strings).
  static Map<String, dynamic>? _mapOf(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.cast<String, dynamic>();
    if (value is String && value.trimLeft().startsWith('{')) {
      try {
        final dynamic decoded = jsonDecode(value);
        if (decoded is Map<String, dynamic>) return decoded;
      } on FormatException {
        return null;
      }
    }
    return null;
  }
}
