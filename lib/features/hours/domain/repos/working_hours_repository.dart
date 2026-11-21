import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/day_schedule.dart';
import '../entities/weekly_hours.dart';

/// The store's weekly opening hours.
abstract class WorkingHoursRepository {
  Future<Either<Failure, WeeklyHours>> getWorkingHours();

  /// Replaces the whole week; returns the schedule as the server saved it.
  Future<Either<Failure, WeeklyHours>> saveWorkingHours(List<DaySchedule> days);
}
