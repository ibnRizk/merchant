import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../../../core/api/status_code.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/guard_failure.dart';
import '../../domain/entities/order_message.dart';
import '../../domain/order_chat_failures.dart';
import '../../domain/repos/order_chat_repository.dart';
import '../datasources/order_chat_remote_data_source.dart';

class OrderChatRepositoryImpl implements OrderChatRepository {
  /// Messages per read (the API allows 1–100).
  static const int pageSize = 50;

  /// The API's limit for a photo.
  static const int maxImageBytes = 5 * 1024 * 1024;

  final OrderChatRemoteDataSource _remote;

  const OrderChatRepositoryImpl({required OrderChatRemoteDataSource remote})
    : _remote = remote;

  @override
  Future<Either<Failure, OrderChatPage>> getMessages(
    int orderId, {
    int? afterId,
    int? beforeId,
  }) => guardFailure(
    () => _remote.getMessages(
      orderId,
      limit: pageSize,
      afterId: afterId,
      beforeId: beforeId,
    ),
  );

  @override
  Future<Either<Failure, OrderMessage>> sendMessage(
    int orderId, {
    String body = '',
    String? imagePath,
  }) async {
    if (imagePath != null) {
      final Either<Failure, int> size = await guardFailure(
        () => File(imagePath).length(),
      );
      final Failure? problem = size.fold(
        (Failure failure) => failure,
        (int bytes) =>
            bytes > maxImageBytes ? const ChatImageTooLargeFailure() : null,
      );
      if (problem != null) return Left<Failure, OrderMessage>(problem);
    }
    final Either<Failure, OrderMessage> result = await guardFailure(
      () =>
          _remote.sendMessage(orderId, body: body.trim(), imagePath: imagePath),
    );
    return result.leftMap(
      (Failure failure) =>
          failure is ServerFailure &&
              failure.statusCode == StatusCode.tooManyRequests
          ? ChatRateLimitedFailure(message: failure.message)
          : failure,
    );
  }

  @override
  Future<Either<Failure, Uint8List>> getImage(OrderMessage message) =>
      guardFailure(() => _remote.getImage(message.orderId, message.id));
}
