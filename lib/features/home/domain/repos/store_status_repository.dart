import 'package:dartz/dartz.dart';

import '../../../../core/entities/store_availability.dart';
import '../../../../core/error/failures.dart';

/// The store's availability button: open now, closed, or follow the
/// working hours.
abstract class StoreStatusRepository {
  Future<Either<Failure, StoreAvailability>> getAvailability();

  /// Returns the availability as the server applied it. Never send
  /// [AvailabilityMode.unknown].
  Future<Either<Failure, StoreAvailability>> setMode(AvailabilityMode mode);
}
