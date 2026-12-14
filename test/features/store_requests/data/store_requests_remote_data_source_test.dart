import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/api/api_endpoints.dart';
import 'package:ssm_merchant/core/error/exceptions.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/features/store_requests/data/datasources/store_requests_remote_data_source.dart';
import 'package:ssm_merchant/features/store_requests/data/models/store_request_models.dart';
import 'package:ssm_merchant/features/store_requests/data/repos/store_requests_repository_impl.dart';
import 'package:ssm_merchant/features/store_requests/domain/entities/store_request.dart';

import '../store_requests_fakes.dart';

const String _baseUrl = 'https://api.ssm-sa.com/api/v1';

/// The list item documented for `GET /vendor/store-requests`.
Map<String, dynamic> _listItem({
  int id = 9,
  String status = 'pending',
  String? rejectionReason,
}) => <String, dynamic>{
  'id': id,
  'status': status,
  'customer': <String, dynamic>{
    'id': 1,
    'name': 'اسم العميل',
    'phone': '+966500000000',
  },
  'request_text': '2 حليب و1 خبز',
  'images_count': 1,
  'delivery_address': 'تربة، السلام',
  'delivery_note': null,
  'delivery_fee': 10,
  'items_amount': null,
  'quote_summary': null,
  'merchant_note': null,
  'quote_expires_at': null,
  'order_id': null,
  'total_amount': null,
  'currency': 'SAR',
  'rejection_reason': rejectionReason,
  'submitted_at': '2026-12-13T23:43:55+00:00',
  'quoted_at': null,
};

void main() {
  late FakeDioConsumer client;
  late StoreRequestsRemoteDataSourceImpl dataSource;
  late StoreRequestsRepositoryImpl repository;

  setUp(() {
    client = FakeDioConsumer();
    dataSource = StoreRequestsRemoteDataSourceImpl(
      client: client,
      baseUrl: _baseUrl,
    );
    repository = StoreRequestsRepositoryImpl(
      remote: dataSource,
      now: () => DateTime(2026, 12, 14, 10),
    );
  });

  group('list', () {
    test('asks for page 1 of 15', () async {
      client.response = <String, dynamic>{
        'total_size': 0,
        'limit': 15,
        'offset': 1,
        'store_requests': <dynamic>[],
      };

      await repository.getRequests();

      expect(client.calls.single.path, ApiEndpoints.storeRequests);
      expect(client.calls.single.query, <String, dynamic>{
        'limit': 15,
        'page': 1,
      });
    });

    test('reads the documented fields', () async {
      client.response = <String, dynamic>{
        'total_size': 4,
        'limit': 15,
        'offset': 1,
        'store_requests': <dynamic>[_listItem()],
      };

      final StoreRequestsPage page = await dataSource.getRequests(
        page: 1,
        limit: 15,
      );
      final StoreRequest request = page.requests.single;

      expect(page.totalSize, 4);
      expect(page.hasMore, isFalse);
      expect(request.id, 9);
      expect(request.status, StoreRequestStatus.pending);
      expect(request.customerName, 'اسم العميل');
      expect(request.customerPhone, '+966500000000');
      expect(request.requestText, '2 حليب و1 خبز');
      expect(request.imagesCount, 1);
      expect(request.deliveryAddress, 'تربة، السلام');
      expect(request.deliveryFee, 10);
      expect(request.quote, isNull);
      expect(request.totalAmount, isNull);
      expect(request.orderId, isNull);
      expect(request.currency, 'SAR');
      expect(
        request.submittedAt,
        DateTime.utc(2026, 12, 13, 23, 43, 55).toLocal(),
      );
    });

    test('more pages remain while page x limit is below the total', () async {
      client.response = <String, dynamic>{
        'total_size': 20,
        'limit': 15,
        'offset': 1,
        'store_requests': <dynamic>[_listItem()],
      };

      expect(
        (await dataSource.getRequests(page: 1, limit: 15)).hasMore,
        isTrue,
      );
    });
  });

  group('status as the merchant sees it', () {
    StoreRequestStatus statusOf(String status, [String? reason]) =>
        StoreRequestModel.fromJson(
          _listItem(status: status, rejectionReason: reason),
        ).status;

    test('pending, quoted and converted', () {
      expect(statusOf('pending'), StoreRequestStatus.pending);
      expect(statusOf('quoted'), StoreRequestStatus.quoted);
      expect(statusOf('converted'), StoreRequestStatus.converted);
      expect(statusOf('accepted'), StoreRequestStatus.converted);
    });

    test('the store rejected it', () {
      expect(statusOf('rejected'), StoreRequestStatus.rejected);
      expect(statusOf('rejected', 'Out of stock'), StoreRequestStatus.rejected);
    });

    test('rejected + customer_cancelled is the customer cancelling', () {
      expect(
        statusOf('rejected', 'customer_cancelled'),
        StoreRequestStatus.cancelled,
      );
      expect(statusOf('cancelled'), StoreRequestStatus.cancelled);
    });

    test('declined is the customer refusing the price', () {
      expect(statusOf('declined'), StoreRequestStatus.declined);
    });
  });

  group('details', () {
    test('unwrap store_request with location and images', () async {
      client.response = <String, dynamic>{
        'store_request': <String, dynamic>{
          ..._listItem(),
          'latitude': '21.0158',
          'longitude': 41.6403,
          'images': <dynamic>[
            <String, dynamic>{
              'id': 5,
              'filename': 'photo.jpg',
              'url': '$_baseUrl/vendor/store-requests/9/images/5',
            },
          ],
        },
      };

      final StoreRequest request = await dataSource.getRequest(9);

      expect(client.calls.single.path, ApiEndpoints.storeRequest(9));
      expect(request.latitude, 21.0158);
      expect(request.longitude, 41.6403);
      expect(request.hasLocation, isTrue);
      expect(request.images, const <StoreRequestImage>[
        StoreRequestImage(
          id: 5,
          filename: 'photo.jpg',
          url: '$_baseUrl/vendor/store-requests/9/images/5',
        ),
      ]);
    });

    test('read the price, total and order once accepted', () async {
      client.response = <String, dynamic>{
        'store_request': <String, dynamic>{
          ..._listItem(status: 'converted'),
          'items_amount': '80.00',
          'quote_summary': '2 حليب، 1 خبز',
          'merchant_note': 'متوفر',
          'total_amount': 90,
          'order_id': 100300,
          'quoted_at': '2026-12-14T08:00:00+00:00',
          'quote_expires_at': '2026-12-14T09:00:00+00:00',
        },
      };

      final StoreRequest request = await dataSource.getRequest(9);

      expect(
        request.quote,
        const StoreRequestQuote(
          itemsAmount: 80,
          summary: '2 حليب، 1 خبز',
          merchantNote: 'متوفر',
        ),
      );
      expect(request.customerTotal, 90);
      expect(request.orderId, 100300);
      expect(request.quoteExpiresAt, DateTime.utc(2026, 12, 14, 9).toLocal());
    });
  });

  group('images', () {
    test('a url on the API is fetched through the client', () async {
      client.response = <int>[1, 2, 3];

      final bytes = await dataSource.getImage(
        9,
        const StoreRequestImage(
          id: 5,
          url: '$_baseUrl/vendor/store-requests/9/images/5',
        ),
      );

      expect(client.calls.single.path, '/vendor/store-requests/9/images/5');
      expect(bytes, <int>[1, 2, 3]);
    });

    test('without a url, the image id builds the path', () async {
      client.response = <int>[1];

      await dataSource.getImage(9, const StoreRequestImage(id: 5));

      expect(client.calls.single.path, ApiEndpoints.storeRequestImage(9, 5));
    });

    test('a url on another host never gets the token: the id is used', () {
      expect(
        storeRequestImagePath(
          9,
          const StoreRequestImage(
            id: 5,
            url: 'https://evil.example.com/vendor/store-requests/9/images/5',
          ),
          baseUrl: _baseUrl,
        ),
        '/vendor/store-requests/9/images/5',
      );
    });

    test('the position in the list is never used', () {
      // Neither a usable url nor an id: there is nothing to fetch, and no
      // `/images/0` guess.
      expect(
        storeRequestImagePath(
          9,
          const StoreRequestImage(id: 0, url: 'https://cdn.example.com/x.jpg'),
          baseUrl: _baseUrl,
        ),
        isNull,
      );
    });

    test('an image that cannot be addressed fails without a request', () async {
      final result = await repository.getImage(
        9,
        const StoreRequestImage(id: 0),
      );

      expect(result.isLeft(), isTrue);
      expect(client.calls, isEmpty);
    });
  });

  group('price', () {
    test('posts the documented body with an Idempotency-Key', () async {
      client.response = <String, dynamic>{'status': 'quoted'};

      await repository.sendQuote(
        aStoreRequest(9),
        const StoreRequestQuote(
          itemsAmount: 80,
          summary: ' 2 حليب، 1 خبز ',
          merchantNote: ' اختياري ',
          validMinutes: 90,
        ),
      );

      expect(client.calls.single.path, ApiEndpoints.storeRequestPrice(9));
      expect(client.calls.single.body, <String, dynamic>{
        'items_amount': 80.0,
        'quote_summary': '2 حليب، 1 خبز',
        'merchant_note': 'اختياري',
        'quote_valid_minutes': 90,
      });
      expect(client.calls.single.headers?['Idempotency-Key'], isNotEmpty);
    });

    test('an empty note is left out', () async {
      client.response = <String, dynamic>{'status': 'quoted'};

      await repository.sendQuote(aStoreRequest(9), aStoreQuote);

      expect(client.calls.single.body!.containsKey('merchant_note'), isFalse);
      expect(client.calls.single.body!['quote_valid_minutes'], 60);
    });

    test('a bare answer marks the request quoted locally', () async {
      client.response = <String, dynamic>{'status': 'quoted'};

      final result = await repository.sendQuote(aStoreRequest(9), aStoreQuote);
      final StoreRequest updated = result.getOrElse(() => aStoreRequest(0));

      expect(updated.status, StoreRequestStatus.quoted);
      expect(updated.quote, aStoreQuote);
      expect(updated.customerTotal, 90);
      expect(updated.quoteExpiresAt, DateTime(2026, 12, 14, 11));
    });

    test(
      '422 store_request_quote_not_actionable is a ConflictFailure',
      () async {
        client.error = const ServerException(
          message: 'The request was cancelled.',
          statusCode: 422,
          code: 'store_request_quote_not_actionable',
        );

        final result = await repository.sendQuote(
          aStoreRequest(9),
          aStoreQuote,
        );

        expect(
          result,
          const Left<Failure, StoreRequest>(
            ConflictFailure(
              message: 'The request was cancelled.',
              code: 'store_request_quote_not_actionable',
            ),
          ),
        );
      },
    );

    test('another 422 stays a validation error', () async {
      client.error = const ServerException(
        message: 'The items amount field is required.',
        statusCode: 422,
      );

      final result = await repository.sendQuote(aStoreRequest(9), aStoreQuote);

      expect(result.fold((Failure f) => f, (_) => null), isA<ServerFailure>());
    });

    test('a retry after a network failure reuses the key', () async {
      repository = StoreRequestsRepositoryImpl(
        remote: dataSource,
        newKey: () => 'key-${client.calls.length}',
      );
      client.error = const InternetConnectionException(message: 'offline');
      await repository.sendQuote(aStoreRequest(9), aStoreQuote);
      client
        ..error = null
        ..response = <String, dynamic>{'status': 'quoted'};

      await repository.sendQuote(aStoreRequest(9), aStoreQuote);

      expect(client.calls.map((c) => c.headers?['Idempotency-Key']), <String>[
        'key-0',
        'key-0',
      ]);
    });
  });

  group('reject', () {
    test('posts the reason when there is one', () async {
      client.response = <String, dynamic>{'status': 'rejected'};

      await repository.reject(aStoreRequest(9), reason: ' الأصناف غير متوفرة ');

      expect(client.calls.single.path, ApiEndpoints.storeRequestReject(9));
      expect(client.calls.single.body, <String, dynamic>{
        'reason': 'الأصناف غير متوفرة',
      });
    });

    test('the reason is optional', () async {
      client.response = <String, dynamic>{'status': 'rejected'};

      final result = await repository.reject(aStoreRequest(9));

      expect(client.calls.single.body, <String, dynamic>{});
      expect(
        result.getOrElse(() => aStoreRequest(0)).status,
        StoreRequestStatus.rejected,
      );
    });

    test('uses the request the server returns', () async {
      client.response = <String, dynamic>{
        'store_request': _listItem(
          status: 'rejected',
          rejectionReason: 'customer_cancelled',
        ),
      };

      final result = await repository.reject(aStoreRequest(9));

      expect(
        result.getOrElse(() => aStoreRequest(0)).status,
        StoreRequestStatus.cancelled,
      );
    });

    test('a request that moved on fails with a ConflictFailure', () async {
      client.error = const ServerException(
        statusCode: 422,
        code: 'store-request-quote-not-actionable',
      );

      final result = await repository.reject(aStoreRequest(9));

      expect(
        result.fold((Failure f) => f, (_) => null),
        isA<ConflictFailure>(),
      );
    });
  });
}
