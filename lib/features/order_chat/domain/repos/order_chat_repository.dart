import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/order_message.dart';

/// The chat between the store and the customer inside an order.
abstract class OrderChatRepository {
  /// The newest messages; with [afterId] the ones after it, with [beforeId]
  /// the page before it. Reading marks the customer's messages as read.
  Future<Either<Failure, OrderChatPage>> getMessages(
    int orderId, {
    int? afterId,
    int? beforeId,
  });

  /// Needs [body], [imagePath] (a local file) or both. Fails with a
  /// `ConflictFailure` when the chat is closed, a `ChatRateLimitedFailure`
  /// or a `ChatImageTooLargeFailure`.
  Future<Either<Failure, OrderMessage>> sendMessage(
    int orderId, {
    String body = '',
    String? imagePath,
  });

  Future<Either<Failure, Uint8List>> getImage(OrderMessage message);
}
