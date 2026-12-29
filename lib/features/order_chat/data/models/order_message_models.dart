import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/json_values.dart';
import '../../domain/entities/order_message.dart';

class OrderMessageModel extends OrderMessage {
  const OrderMessageModel({
    required super.id,
    required super.orderId,
    required super.isMine,
    super.body,
    super.hasImage,
    super.createdAt,
  });

  /// `image_url` only tells that there is a photo: its path is built from
  /// the ids, so the session token never goes to a URL the response names.
  factory OrderMessageModel.fromJson(Map<String, dynamic> json) {
    final int id = jsonInt(json['id']);
    if (id <= 0) throw ServerException.unexpectedResponse();
    return OrderMessageModel(
      id: id,
      orderId: jsonInt(json['order_id']),
      isMine: json.containsKey('is_mine')
          ? isTruthy(json['is_mine'])
          : jsonText(json['sender_type']) == 'merchant',
      body: jsonText(json['body']),
      hasImage: jsonText(json['image_url']).isNotEmpty,
      createdAt: DateTime.tryParse(jsonText(json['created_at']))?.toLocal(),
    );
  }
}

class OrderChatPageModel extends OrderChatPage {
  const OrderChatPageModel({
    required super.messages,
    required super.canSend,
    super.customerName,
    super.hasMore,
  });

  /// The API sends no "has more" flag: a full page ([limit] messages) means
  /// there may be another.
  factory OrderChatPageModel.fromJson(
    Map<String, dynamic> json, {
    required int limit,
  }) {
    final List<OrderMessage> messages = <OrderMessage>[
      for (final Map<String, dynamic> item in jsonMaps(json['messages']))
        OrderMessageModel.fromJson(item),
    ];
    final dynamic otherParty = json['other_party'];
    return OrderChatPageModel(
      messages: messages,
      canSend: isTruthy(json['can_send']),
      customerName: otherParty is Map ? jsonText(otherParty['name']) : '',
      hasMore: messages.length >= limit,
    );
  }
}
