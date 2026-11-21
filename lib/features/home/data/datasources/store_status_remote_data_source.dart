import '../../../../core/api/api_endpoints.dart';
import '../../../../core/api/dio_consumer.dart';
import '../../../../core/entities/store_availability.dart';
import '../../../../core/models/store_availability_model.dart';

/// Talks to `GET` and `POST /vendor/availability`. Throws `AppException`s;
/// the repository turns them into failures.
abstract class StoreStatusRemoteDataSource {
  Future<StoreAvailability> getAvailability();

  Future<StoreAvailability> setMode(AvailabilityMode mode);
}

class StoreStatusRemoteDataSourceImpl implements StoreStatusRemoteDataSource {
  final DioConsumer _client;

  const StoreStatusRemoteDataSourceImpl({required DioConsumer client})
    : _client = client;

  @override
  Future<StoreAvailability> getAvailability() async =>
      StoreAvailabilityModel.fromResponse(
        await _client.get(ApiEndpoints.availability),
      );

  /// Answers `{message, active, availability}`; only `availability` is read.
  @override
  Future<StoreAvailability> setMode(AvailabilityMode mode) async =>
      StoreAvailabilityModel.fromResponse(
        await _client.post(
          ApiEndpoints.availability,
          body: <String, dynamic>{'mode': mode.wireName},
        ),
      );
}
