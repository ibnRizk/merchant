import '../entities/store_availability.dart';
import '../error/exceptions.dart';
import '../utils/json_values.dart';

/// Parses the `availability` object:
/// `{mode, is_accepting_orders, ignores_working_hours, has_working_hours,
/// within_working_hours, timezone, local_time, modes}`.
class StoreAvailabilityModel extends StoreAvailability {
  const StoreAvailabilityModel({
    required super.mode,
    required super.isAcceptingOrders,
    super.ignoresWorkingHours,
    super.hasWorkingHours,
    super.withinWorkingHours,
    super.timezone,
    super.localTime,
    super.modes,
  });

  factory StoreAvailabilityModel.fromJson(Map<String, dynamic> json) {
    final List<AvailabilityMode> modes = _modesOf(json['modes']);
    return StoreAvailabilityModel(
      mode: AvailabilityMode.fromApi(jsonText(json['mode'])),
      isAcceptingOrders: isTruthy(json['is_accepting_orders']),
      ignoresWorkingHours: isTruthy(json['ignores_working_hours']),
      hasWorkingHours: isTruthy(json['has_working_hours']),
      withinWorkingHours: isTruthy(json['within_working_hours']),
      timezone: jsonText(json['timezone']),
      localTime: jsonText(json['local_time']),
      modes: modes.isEmpty ? AvailabilityMode.selectable : modes,
    );
  }

  /// The `availability` object of a response:
  /// `GET/POST /vendor/availability`, `/vendor/working-hours` and
  /// `/vendor/update-active-status` all wrap it the same way.
  ///
  /// Throws [ServerException] when it is missing: the status bar must never
  /// show a guess.
  static StoreAvailability fromResponse(dynamic response) {
    final StoreAvailability? availability = tryFromResponse(response);
    if (availability == null) throw ServerException.unexpectedResponse();
    return availability;
  }

  /// Like [fromResponse], but `null` when the response carries no
  /// `availability` (e.g. an older server).
  static StoreAvailability? tryFromResponse(dynamic response) {
    final dynamic availability = response is Map
        ? response['availability']
        : null;
    return availability is Map<String, dynamic>
        ? StoreAvailabilityModel.fromJson(availability)
        : null;
  }

  /// `["open", "closed", "schedule"]`, or objects such as
  /// `[{"mode": "open", "label": "..."}]`. Unknown modes are dropped.
  static List<AvailabilityMode> _modesOf(dynamic value) {
    if (value is! List) return const <AvailabilityMode>[];
    final Set<AvailabilityMode> found = <AvailabilityMode>{
      for (final dynamic item in value)
        AvailabilityMode.fromApi(
          item is Map
              ? jsonText(item['mode'] ?? item['value'] ?? item['key'])
              : jsonText(item),
        ),
    }..remove(AvailabilityMode.unknown);
    // Display order stays ours, whatever order the server lists them in.
    return <AvailabilityMode>[
      for (final AvailabilityMode mode in AvailabilityMode.selectable)
        if (found.contains(mode)) mode,
    ];
  }
}
