import '../../../domain/entities/order_message.dart';

sealed class OrderChatState {
  const OrderChatState();
}

final class OrderChatLoading extends OrderChatState {
  const OrderChatLoading();
}

final class OrderChatLoadFailure extends OrderChatState {
  final String message;

  const OrderChatLoadFailure(this.message);
}

final class OrderChatLoaded extends OrderChatState {
  /// Oldest first.
  final List<OrderMessage> messages;
  final bool canSend;
  final String customerName;
  final bool hasOlder;
  final bool isLoadingOlder;

  /// The older page failed; scrolling stops retrying until asked to.
  final bool loadOlderFailed;
  final bool isSending;

  /// Describes only the emit it came with (see [OrderChatNotice]).
  final OrderChatNotice? notice;

  const OrderChatLoaded({
    required this.messages,
    required this.canSend,
    this.customerName = '',
    this.hasOlder = false,
    this.isLoadingOlder = false,
    this.loadOlderFailed = false,
    this.isSending = false,
    this.notice,
  });

  /// [notice] is not carried over.
  OrderChatLoaded copyWith({
    List<OrderMessage>? messages,
    bool? canSend,
    String? customerName,
    bool? hasOlder,
    bool? isLoadingOlder,
    bool? loadOlderFailed,
    bool? isSending,
    OrderChatNotice? notice,
  }) => OrderChatLoaded(
    messages: messages ?? this.messages,
    canSend: canSend ?? this.canSend,
    customerName: customerName ?? this.customerName,
    hasOlder: hasOlder ?? this.hasOlder,
    isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
    loadOlderFailed: loadOlderFailed ?? this.loadOlderFailed,
    isSending: isSending ?? this.isSending,
    notice: notice,
  );
}

/// A one-off outcome of sending. Never const, so a listener can tell a
/// fresh notice apart with `identical`.
sealed class OrderChatNotice {
  const OrderChatNotice();
}

/// The composer can be cleared.
final class ChatMessageSentNotice extends OrderChatNotice {
  // Not const: each notice must be a distinct instance.
  ChatMessageSentNotice();
}

/// HTTP 409 `chat_closed`: the order isn't accepted yet, or it ended.
final class ChatClosedNotice extends OrderChatNotice {
  ChatClosedNotice();
}

final class ChatRateLimitedNotice extends OrderChatNotice {
  ChatRateLimitedNotice();
}

final class ChatImageTooLargeNotice extends OrderChatNotice {
  ChatImageTooLargeNotice();
}

final class ChatSendFailedNotice extends OrderChatNotice {
  final String message;

  ChatSendFailedNotice(this.message);
}
