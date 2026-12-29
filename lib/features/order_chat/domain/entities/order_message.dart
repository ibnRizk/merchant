import 'package:equatable/equatable.dart';

/// One message of an order's chat between the store and the customer: text,
/// a photo, or both.
class OrderMessage extends Equatable {
  /// The longest text the API accepts.
  static const int maxBodyLength = 2000;

  /// Grows with time, so it also orders the chat.
  final int id;
  final int orderId;

  /// Sent by the store.
  final bool isMine;
  final String body;

  /// The photo itself is private and fetched separately, with the session.
  final bool hasImage;
  final DateTime? createdAt;

  const OrderMessage({
    required this.id,
    required this.orderId,
    required this.isMine,
    this.body = '',
    this.hasImage = false,
    this.createdAt,
  });

  @override
  List<Object?> get props => [id, orderId, isMine, body, hasImage, createdAt];
}

/// One read of an order's chat, oldest message first.
class OrderChatPage extends Equatable {
  final List<OrderMessage> messages;

  /// Only between accepting the order and its delivery or cancellation;
  /// reading is always allowed.
  final bool canSend;
  final String customerName;

  /// More messages may exist past this page, in the direction it was read.
  final bool hasMore;

  const OrderChatPage({
    required this.messages,
    required this.canSend,
    this.customerName = '',
    this.hasMore = false,
  });

  @override
  List<Object?> get props => [messages, canSend, customerName, hasMore];
}
