import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/api/api_endpoints.dart';
import 'package:ssm_merchant/core/entities/store_availability.dart';
import 'package:ssm_merchant/core/error/exceptions.dart';
import 'package:ssm_merchant/features/home/data/datasources/store_status_remote_data_source.dart';

import '../../../helpers/fake_dio_consumer.dart';

Map<String, dynamic> availability(String mode, {bool accepting = true}) =>
    <String, dynamic>{
      'mode': mode,
      'is_accepting_orders': accepting,
      'ignores_working_hours': mode != 'schedule',
      'has_working_hours': true,
      'within_working_hours': false,
      'timezone': 'Asia/Riyadh',
      'local_time': '2026-11-21 23:30',
      'modes': <String>['open', 'closed', 'schedule'],
    };

void main() {
  late FakeDioConsumer client;
  late StoreStatusRemoteDataSourceImpl dataSource;

  setUp(() {
    client = FakeDioConsumer();
    dataSource = StoreStatusRemoteDataSourceImpl(client: client);
  });

  test('reads GET /vendor/availability', () async {
    client.response = <String, dynamic>{'availability': availability('open')};

    final StoreAvailability result = await dataSource.getAvailability();

    expect(client.calls.single.verb, 'GET');
    expect(client.calls.single.path, ApiEndpoints.availability);
    expect(result.mode, AvailabilityMode.open);
    expect(result.isAcceptingOrders, isTrue);
  });

  test('posts the mode to /vendor/availability', () async {
    client.response = <String, dynamic>{
      'message': 'ok',
      'active': false,
      'availability': availability('closed', accepting: false),
    };

    await dataSource.setMode(AvailabilityMode.closed);

    expect(client.calls.single.verb, 'POST');
    expect(client.calls.single.path, ApiEndpoints.availability);
    expect(client.calls.single.body, <String, dynamic>{'mode': 'closed'});
  });

  test("returns the server's availability, not the requested one", () async {
    client.response = <String, dynamic>{
      'availability': availability('schedule', accepting: false),
    };

    final StoreAvailability result = await dataSource.setMode(
      AvailabilityMode.open,
    );

    expect(result.mode, AvailabilityMode.schedule);
    expect(result.isAcceptingOrders, isFalse);
  });

  test('a response without availability is an error, not a guess', () async {
    client.response = <String, dynamic>{'message': 'ok', 'active': true};

    expect(
      () => dataSource.setMode(AvailabilityMode.open),
      throwsA(isA<ServerException>()),
    );
  });
}
