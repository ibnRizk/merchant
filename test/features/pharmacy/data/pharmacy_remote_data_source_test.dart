import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/api/api_endpoints.dart';
import 'package:ssm_merchant/core/error/exceptions.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/features/pharmacy/data/datasources/pharmacy_remote_data_source.dart';
import 'package:ssm_merchant/features/pharmacy/data/repos/pharmacy_repository_impl.dart';
import 'package:ssm_merchant/features/pharmacy/domain/entities/pharmacy_request.dart';

import '../pharmacy_fakes.dart';

void main() {
  late FakeDioConsumer client;
  late PharmacyRemoteDataSourceImpl dataSource;
  late PharmacyRepositoryImpl repository;

  setUp(() {
    client = FakeDioConsumer();
    dataSource = PharmacyRemoteDataSourceImpl(client: client);
    repository = PharmacyRepositoryImpl(remote: dataSource);
  });

  test('lists requests from the paged response', () async {
    client.response = <String, dynamic>{
      'total_size': 1,
      'pharmacy_requests': <dynamic>[
        <String, dynamic>{
          'id': 3,
          'status': 'submitted',
          'customer': <String, dynamic>{'f_name': 'Sara', 'l_name': 'Ali'},
          'note': 'Panadol x2',
          'has_prescription': 1,
        },
      ],
    };

    final List<PharmacyRequest> requests = await dataSource.getRequests(
      limit: 50,
    );

    expect(client.calls.single.path, ApiEndpoints.pharmacyRequests);
    expect(client.calls.single.query?['limit'], 50);
    expect(requests.single.customerName, 'Sara Ali');
    expect(requests.single.customerNote, 'Panadol x2');
    expect(requests.single.hasPrescription, isTrue);
    expect(requests.single.quote, isNull);
  });

  test('details unwrap pharmacy_request and read the last quote', () async {
    client.response = <String, dynamic>{
      'pharmacy_request': <String, dynamic>{
        'id': 3,
        'status': 'quoted',
        'medicine_amount': '185.50',
        'medicine_summary': 'Panadol',
        'pharmacy_note': 'Generic ok',
      },
    };

    final PharmacyRequest request = await dataSource.getRequest(3);

    expect(request.status, PharmacyRequestStatus.quoted);
    expect(
      request.quote,
      const PharmacyQuote(
        amount: 185.5,
        summary: 'Panadol',
        note: 'Generic ok',
      ),
    );
  });

  group('totals', () {
    test('reads delivery_fee, total_amount and order_id', () async {
      client.response = <String, dynamic>{
        'pharmacy_request': <String, dynamic>{
          'id': 3,
          'status': 'converted',
          'medicine_amount': 90,
          'delivery_fee': '33',
          'total_amount': 123,
          'order_id': 100120,
        },
      };

      final PharmacyRequest request = await dataSource.getRequest(3);

      expect(request.deliveryFee, 33);
      expect(request.totalAmount, 123);
      expect(request.orderId, 100120);
    });

    test('missing amounts stay null, not zero', () async {
      client.response = <String, dynamic>{
        'pharmacy_request': <String, dynamic>{
          'id': 3,
          'status': 'submitted',
          'total_amount': null,
        },
      };

      final PharmacyRequest request = await dataSource.getRequest(3);

      expect(request.deliveryFee, isNull);
      expect(request.totalAmount, isNull);
      expect(request.orderId, isNull);
    });

    test('reads the order id from a nested order', () async {
      client.response = <String, dynamic>{
        'pharmacy_request': <String, dynamic>{
          'id': 3,
          'status': 'converted',
          'order': <String, dynamic>{'id': 77},
        },
      };

      expect((await dataSource.getRequest(3)).orderId, 77);
    });
  });

  test('the prescription is fetched as bytes', () async {
    client.response = <int>[1, 2, 3];

    final bytes = await dataSource.getPrescription(3);

    expect(client.calls.single.path, ApiEndpoints.pharmacyPrescription(3));
    expect(bytes, <int>[1, 2, 3]);
  });

  group('quote', () {
    test('posts the quote and marks the request quoted', () async {
      client.response = <String, dynamic>{'status': 'quoted'};
      const PharmacyQuote quote = PharmacyQuote(
        amount: 185.5,
        summary: ' Panadol ',
        note: ' ',
      );

      final result = await repository.sendQuote(aRequest(3), quote);

      expect(client.calls.single.path, ApiEndpoints.pharmacyQuote(3));
      expect(client.calls.single.body, <String, dynamic>{
        'medicine_amount': 185.5,
        'medicine_summary': 'Panadol',
      });
      final PharmacyRequest updated = result.getOrElse(() => aRequest(0));
      expect(updated.status, PharmacyRequestStatus.quoted);
      expect(updated.quote, quote);
    });

    test('a request that moved on fails with a ConflictFailure', () async {
      client.error = const ServerException(
        message: 'Not actionable',
        statusCode: 422,
        code: 'pharmacy_request_not_actionable',
      );

      final result = await repository.sendQuote(aRequest(3), aQuote);

      expect(
        result,
        const Left<Failure, PharmacyRequest>(
          ConflictFailure(
            message: 'Not actionable',
            code: 'pharmacy_request_not_actionable',
          ),
        ),
      );
    });

    test('a validation error keeps the server message', () async {
      client.error = const ServerException(
        message: 'The medicine summary field is required.',
        statusCode: 422,
      );

      final result = await repository.sendQuote(aRequest(3), aQuote);

      expect(
        result,
        const Left<Failure, PharmacyRequest>(
          ServerFailure(
            message: 'The medicine summary field is required.',
            statusCode: 422,
          ),
        ),
      );
    });

    test('sends an Idempotency-Key', () async {
      client.response = <String, dynamic>{'status': 'quoted'};

      await repository.sendQuote(aRequest(3), aQuote);

      expect(client.calls.single.headers?['Idempotency-Key'], isNotEmpty);
    });

    test('a retry after a network failure reuses the key', () async {
      repository = PharmacyRepositoryImpl(
        remote: dataSource,
        newKey: () => 'key-${client.calls.length}',
      );
      client.error = const InternetConnectionException(message: 'offline');
      await repository.sendQuote(aRequest(3), aQuote);
      client
        ..error = null
        ..response = <String, dynamic>{'status': 'quoted'};

      await repository.sendQuote(aRequest(3), aQuote);

      expect(client.calls.map((c) => c.headers?['Idempotency-Key']), <String>[
        'key-0',
        'key-0',
      ]);
    });

    test('a changed price after a network failure gets a new key', () async {
      repository = PharmacyRepositoryImpl(
        remote: dataSource,
        newKey: () => 'key-${client.calls.length}',
      );
      client.error = const InternetConnectionException(message: 'offline');
      await repository.sendQuote(aRequest(3), aQuote);

      await repository.sendQuote(
        aRequest(3),
        const PharmacyQuote(amount: 90, summary: 'Panadol'),
      );

      expect(client.calls.map((c) => c.headers?['Idempotency-Key']), <String>[
        'key-0',
        'key-1',
      ]);
    });

    test('re-quoting drops the old total so it is recomputed', () async {
      client.response = <String, dynamic>{'status': 'quoted'};
      const PharmacyRequest priced = PharmacyRequest(
        id: 3,
        status: PharmacyRequestStatus.quoted,
        quote: PharmacyQuote(amount: 50, summary: 'x'),
        deliveryFee: 33,
        totalAmount: 83,
      );

      final result = await repository.sendQuote(
        priced,
        const PharmacyQuote(amount: 90, summary: 'x'),
      );

      expect(result.getOrElse(() => aRequest(0)).customerTotal, 123);
    });
  });

  group('reject', () {
    test('posts only the readable reason, with an Idempotency-Key', () async {
      client.response = <String, dynamic>{'status': 'rejected'};

      await repository.reject(
        aRequest(3),
        reason: ' الدواء غير متوفر — نفد من المخزون ',
      );

      expect(client.calls.single.verb, 'POST');
      expect(client.calls.single.path, ApiEndpoints.pharmacyReject(3));
      // The endpoint takes `reason` only: no `note` field.
      expect(client.calls.single.body, <String, dynamic>{
        'reason': 'الدواء غير متوفر — نفد من المخزون',
      });
      expect(client.calls.single.headers?['Idempotency-Key'], isNotEmpty);
    });

    test('a retry after a network failure reuses the key', () async {
      repository = PharmacyRepositoryImpl(
        remote: dataSource,
        newKey: () => 'key-${client.calls.length}',
      );
      client.error = const InternetConnectionException(message: 'offline');
      await repository.reject(aRequest(3), reason: 'Out of stock');
      client
        ..error = null
        ..response = <String, dynamic>{'status': 'rejected'};

      // Same reason modulo whitespace: the same request.
      await repository.reject(aRequest(3), reason: ' Out of stock ');

      expect(client.calls.map((c) => c.headers?['Idempotency-Key']), <String>[
        'key-0',
        'key-0',
      ]);
    });

    test('marks the request rejected when the response has no body', () async {
      client.response = <String, dynamic>{'message': 'ok'};

      final result = await repository.reject(
        aRequest(3),
        reason: 'Out of stock',
      );

      expect(
        result.getOrElse(() => aRequest(0)).status,
        PharmacyRequestStatus.rejected,
      );
    });

    test('uses the request the server returns', () async {
      client.response = <String, dynamic>{
        'pharmacy_request': <String, dynamic>{'id': 3, 'status': 'rejected'},
      };

      final result = await repository.reject(
        aRequest(3),
        reason: 'Out of stock',
      );

      expect(
        result.getOrElse(() => aRequest(0)).status,
        PharmacyRequestStatus.rejected,
      );
    });

    test('a request that moved on fails with a ConflictFailure', () async {
      client.error = const ServerException(
        message: 'Not actionable',
        statusCode: 422,
        code: 'pharmacy-request-not-actionable',
      );

      final result = await repository.reject(
        aRequest(3),
        reason: 'Out of stock',
      );

      expect(
        result.fold((Failure f) => f, (_) => null),
        isA<ConflictFailure>(),
      );
    });
  });
}
