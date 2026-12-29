import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/api/api_endpoints.dart';
import '../../../../core/api/dio_consumer.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/order_message.dart';
import '../models/order_message_models.dart';

/// Talks to `/vendor/orders/{order}/messages`. Throws [AppException]s; the
/// repository turns them into failures. A closed chat (HTTP 409
/// `chat_closed`) surfaces as a [ConflictException].
abstract class OrderChatRemoteDataSource {
  Future<OrderChatPage> getMessages(
    int orderId, {
    required int limit,
    int? afterId,
    int? beforeId,
  });

  Future<OrderMessage> sendMessage(
    int orderId, {
    required String body,
    String? imagePath,
  });

  Future<Uint8List> getImage(int orderId, int messageId);
}

class OrderChatRemoteDataSourceImpl implements OrderChatRemoteDataSource {
  final DioConsumer _client;

  const OrderChatRemoteDataSourceImpl({required DioConsumer client})
    : _client = client;

  @override
  Future<OrderChatPage> getMessages(
    int orderId, {
    required int limit,
    int? afterId,
    int? beforeId,
  }) async => OrderChatPageModel.fromJson(
    _asMap(
      await _client.get(
        ApiEndpoints.orderMessages(orderId),
        queryParameters: <String, dynamic>{
          'limit': limit,
          if (afterId != null) 'after_id': afterId,
          if (beforeId != null) 'before_id': beforeId,
        },
      ),
    ),
    limit: limit,
  );

  @override
  Future<OrderMessage> sendMessage(
    int orderId, {
    required String body,
    String? imagePath,
  }) async {
    final Map<String, dynamic> json = _asMap(
      await _client.post(
        ApiEndpoints.orderMessages(orderId),
        formData: FormData.fromMap(<String, dynamic>{
          if (body.isNotEmpty) 'body': body,
          if (imagePath != null)
            'image': await MultipartFile.fromFile(imagePath),
        }),
      ),
    );
    return OrderMessageModel.fromJson(_asMap(json['message']));
  }

  @override
  Future<Uint8List> getImage(int orderId, int messageId) async =>
      Uint8List.fromList(
        await _client.getBytes(
          ApiEndpoints.orderMessageImage(orderId, messageId),
        ),
      );

  Map<String, dynamic> _asMap(dynamic response) {
    if (response is Map<String, dynamic>) return response;
    throw ServerException.unexpectedResponse();
  }
}
