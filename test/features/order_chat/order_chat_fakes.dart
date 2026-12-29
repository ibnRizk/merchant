import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/features/order_chat/domain/entities/order_message.dart';
import 'package:ssm_merchant/features/order_chat/domain/repos/order_chat_repository.dart';

OrderMessage message(
  int id, {
  bool isMine = false,
  String? body,
  bool hasImage = false,
}) => OrderMessage(
  id: id,
  orderId: 100120,
  isMine: isMine,
  body: body ?? 'Message $id',
  hasImage: hasImage,
  createdAt: DateTime(2026, 12, 28, 14, 20),
);

OrderChatPage chatPage(
  List<int> ids, {
  bool canSend = true,
  bool hasMore = false,
}) => OrderChatPage(
  messages: <OrderMessage>[for (final int id in ids) message(id)],
  canSend: canSend,
  customerName: 'Sara',
  hasMore: hasMore,
);

typedef ChatRead = ({int? afterId, int? beforeId});

class FakeOrderChatRepository implements OrderChatRepository {
  Future<Either<Failure, OrderChatPage>> Function(ChatRead read) onRead =
      (_) async => Right<Failure, OrderChatPage>(chatPage(<int>[1, 2]));
  Either<Failure, OrderMessage> sendResult = Right<Failure, OrderMessage>(
    message(9, isMine: true),
  );
  Either<Failure, Uint8List> imageResult = const Left<Failure, Uint8List>(
    ServerFailure(message: 'gone'),
  );

  final List<ChatRead> reads = <ChatRead>[];
  final List<({String body, String? imagePath})> sent =
      <({String body, String? imagePath})>[];
  int imageReads = 0;

  @override
  Future<Either<Failure, OrderChatPage>> getMessages(
    int orderId, {
    int? afterId,
    int? beforeId,
  }) {
    final ChatRead read = (afterId: afterId, beforeId: beforeId);
    reads.add(read);
    return onRead(read);
  }

  @override
  Future<Either<Failure, OrderMessage>> sendMessage(
    int orderId, {
    String body = '',
    String? imagePath,
  }) async {
    sent.add((body: body, imagePath: imagePath));
    return sendResult;
  }

  @override
  Future<Either<Failure, Uint8List>> getImage(OrderMessage message) async {
    imageReads++;
    return imageResult;
  }
}
