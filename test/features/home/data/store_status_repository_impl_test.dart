import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/entities/store_availability.dart';
import 'package:ssm_merchant/core/error/exceptions.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/features/home/data/datasources/store_status_remote_data_source.dart';
import 'package:ssm_merchant/features/home/data/repos/store_status_repository_impl.dart';

import '../../../helpers/fake_dio_consumer.dart';
import 'store_status_remote_data_source_test.dart' show availability;

void main() {
  late FakeDioConsumer client;
  late StoreStatusRepositoryImpl repository;

  setUp(() {
    client = FakeDioConsumer();
    repository = StoreStatusRepositoryImpl(
      remote: StoreStatusRemoteDataSourceImpl(client: client),
    );
  });

  test('returns the availability on success', () async {
    client.response = <String, dynamic>{'availability': availability('open')};

    final result = await repository.setMode(AvailabilityMode.open);

    expect(
      result.fold((_) => null, (StoreAvailability a) => a.mode),
      AvailabilityMode.open,
    );
  });

  test('maps an exception to its failure', () async {
    client.error = const UnauthorizedException(
      message: 'merchant-not-approved',
    );

    final result = await repository.getAvailability();

    expect(
      result.fold((Failure f) => f, (_) => null),
      const UnauthorizedFailure(message: 'merchant-not-approved'),
    );
  });
}
