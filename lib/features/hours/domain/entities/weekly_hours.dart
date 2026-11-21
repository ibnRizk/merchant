import 'package:equatable/equatable.dart';

import 'day_schedule.dart';

/// The store's week as `/vendor/working-hours` returns it.
class WeeklyHours extends Equatable {
  /// All seven days, Sunday first.
  final List<DaySchedule> days;

  /// IANA name the hours are read in (`Asia/Riyadh`); empty when the
  /// server sent none.
  final String timezone;

  const WeeklyHours({required this.days, this.timezone = ''});

  @override
  List<Object?> get props => [days, timezone];
}
