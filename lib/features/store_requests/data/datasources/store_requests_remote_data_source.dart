import 'dart:typed_data';

import '../../../../core/api/api_endpoints.dart';
import '../../../../core/api/dio_consumer.dart';
import '../../../../core/api/status_code.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/store_request.dart';
import '../models/store_request_models.dart';

/// Talks to `/vendor/store-requests`. Throws [AppException]s; the repository
/// turns them into failures. A request that can no longer be priced or
/// rejected (HTTP 422 `store_request_quote_not_actionable`) surfaces as a
/// [ConflictException]: its state changed, like a 409.
abstract class StoreRequestsRemoteDataSource {
  Future<StoreRequestsPage> getRequests({
    required int page,
    required int limit,
  });

  Future<StoreRequest> getRequest(int id);

  Future<Uint8List> getImage(int requestId, StoreRequestImage image);

  /// The updated request when the response carries it, else `null`.
  Future<StoreRequest?> sendQuote(
    int id,
    StoreRequestQuote quote, {
    required String idempotencyKey,
  });

  /// The updated request when the response carries it, else `null`.
  Future<StoreRequest?> reject(
    int id, {
    required String reason,
    required String idempotencyKey,
  });
}

class StoreRequestsRemoteDataSourceImpl
    implements StoreRequestsRemoteDataSource {
  static const String notActionableCode = 'store_request_quote_not_actionable';

  final DioConsumer _client;

  /// The API's base URL, to tell an image `url` on the API (fetched with
  /// the session) from one elsewhere (never sent the session token).
  final String _baseUrl;

  const StoreRequestsRemoteDataSourceImpl({
    required DioConsumer client,
    required String baseUrl,
  }) : _client = client,
       _baseUrl = baseUrl;

  @override
  Future<StoreRequestsPage> getRequests({
    required int page,
    required int limit,
  }) async => parseStoreRequestsPage(
    await _client.get(
      ApiEndpoints.storeRequests,
      queryParameters: <String, dynamic>{'limit': limit, 'page': page},
    ),
    page: page,
    limit: limit,
  );

  @override
  Future<StoreRequest> getRequest(int id) async {
    final dynamic response = await _client.get(ApiEndpoints.storeRequest(id));
    if (response is! Map<String, dynamic>) {
      throw ServerException.unexpectedResponse();
    }
    final dynamic request = response['store_request'];
    return StoreRequestModel.fromJson(
      request is Map<String, dynamic> ? request : response,
    );
  }

  @override
  Future<Uint8List> getImage(int requestId, StoreRequestImage image) async {
    final String? path = storeRequestImagePath(
      requestId,
      image,
      baseUrl: _baseUrl,
    );
    if (path == null) throw ServerException.unexpectedResponse();
    return Uint8List.fromList(await _client.getBytes(path));
  }

  @override
  Future<StoreRequest?> sendQuote(
    int id,
    StoreRequestQuote quote, {
    required String idempotencyKey,
  }) => _command(
    ApiEndpoints.storeRequestPrice(id),
    quote.toJson(),
    idempotencyKey,
  );

  @override
  Future<StoreRequest?> reject(
    int id, {
    required String reason,
    required String idempotencyKey,
  }) => _command(
    ApiEndpoints.storeRequestReject(id),
    storeRequestRejectBody(reason),
    idempotencyKey,
  );

  Future<StoreRequest?> _command(
    String path,
    Map<String, dynamic> body,
    String idempotencyKey,
  ) async {
    final dynamic response;
    try {
      response = await _client.post(
        path,
        body: body,
        headers: <String, String>{'Idempotency-Key': idempotencyKey},
      );
    } on ServerException catch (error) {
      if (error.statusCode == StatusCode.unProcessableContent &&
          error.code?.replaceAll('-', '_') == notActionableCode) {
        throw ConflictException(message: error.message, code: error.code);
      }
      rethrow;
    }
    final dynamic request = response is Map ? response['store_request'] : null;
    return request is Map<String, dynamic>
        ? StoreRequestModel.fromJson(request)
        : null;
  }
}
