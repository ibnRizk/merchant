import 'package:equatable/equatable.dart';

/// How the store decides whether it takes orders. Each mode stays until the
/// merchant picks another one.
enum AvailabilityMode {
  /// Takes orders now, even outside the working hours.
  open('open'),

  /// Takes no orders, even inside the working hours.
  closed('closed'),

  /// Takes orders inside the working hours only.
  schedule('schedule'),

  /// A mode this app doesn't know yet. Never sent.
  unknown('');

  const AvailabilityMode(this.wireName);

  /// The `mode` value of `/vendor/availability`.
  final String wireName;

  /// The modes the merchant can pick, in display order.
  static const List<AvailabilityMode> selectable = <AvailabilityMode>[
    open,
    schedule,
    closed,
  ];

  static AvailabilityMode fromApi(String? value) {
    final String normalized = value?.trim().toLowerCase() ?? '';
    for (final AvailabilityMode mode in selectable) {
      if (mode.wireName == normalized) return mode;
    }
    return unknown;
  }
}

/// Whether the store takes orders right now, and why. Shared by
/// `/vendor/availability`, `/vendor/working-hours` and
/// `/vendor/update-active-status`, which all carry this object.
class StoreAvailability extends Equatable {
  final AvailabilityMode mode;

  /// The answer customers get: can they order now? Always read this, never
  /// work it out from the schedule.
  final bool isAcceptingOrders;

  /// `true` in [AvailabilityMode.open] and [AvailabilityMode.closed].
  final bool ignoresWorkingHours;

  final bool hasWorkingHours;

  /// The current time falls inside today's working hours.
  final bool withinWorkingHours;

  /// IANA name the working hours are read in, e.g. `Asia/Riyadh`. Empty
  /// when the server sent none.
  final String timezone;

  /// The store's local time as the server formats it; empty when missing.
  final String localTime;

  /// The modes the server accepts; [AvailabilityMode.selectable] when it
  /// sent no list.
  final List<AvailabilityMode> modes;

  const StoreAvailability({
    required this.mode,
    required this.isAcceptingOrders,
    this.ignoresWorkingHours = false,
    this.hasWorkingHours = false,
    this.withinWorkingHours = false,
    this.timezone = '',
    this.localTime = '',
    this.modes = AvailabilityMode.selectable,
  });

  /// What switching to [next] should look like before the server answers.
  /// The server's reply replaces it.
  StoreAvailability expecting(AvailabilityMode next) => StoreAvailability(
    mode: next,
    isAcceptingOrders: switch (next) {
      AvailabilityMode.open => true,
      AvailabilityMode.closed => false,
      AvailabilityMode.schedule => withinWorkingHours,
      AvailabilityMode.unknown => isAcceptingOrders,
    },
    ignoresWorkingHours: next != AvailabilityMode.schedule,
    hasWorkingHours: hasWorkingHours,
    withinWorkingHours: withinWorkingHours,
    timezone: timezone,
    localTime: localTime,
    modes: modes,
  );

  @override
  List<Object?> get props => [
    mode,
    isAcceptingOrders,
    ignoresWorkingHours,
    hasWorkingHours,
    withinWorkingHours,
    timezone,
    localTime,
    modes,
  ];
}
