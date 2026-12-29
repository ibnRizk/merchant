import 'dart:async';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure_message.dart';
import '../../../../../core/error/failures.dart';
import '../../../domain/entities/order_message.dart';
import '../../../domain/order_chat_failures.dart';
import '../../../domain/repos/order_chat_repository.dart';
import 'order_chat_state.dart';

export 'order_chat_state.dart';

/// One order's chat: the messages, older pages, and sending.
class OrderChatCubit extends Cubit<OrderChatState> {
  final OrderChatRepository _repository;
  int? _orderId;
  int _generation = 0;

  /// The newest message the server listed. Not simply the last one shown:
  /// a message just sent can be newer than one from the customer that
  /// hasn't been read yet, which must not be skipped.
  int? _syncedId;
  bool _isSyncing = false;
  bool _syncAgain = false;

  OrderChatCubit({required OrderChatRepository repository})
    : _repository = repository,
      super(const OrderChatLoading());

  Future<void> load(int orderId) async {
    _orderId = orderId;
    _syncedId = null;
    final int generation = ++_generation;
    emit(const OrderChatLoading());
    final Either<Failure, OrderChatPage> result = await _repository.getMessages(
      orderId,
    );
    if (isClosed || generation != _generation) return;

    emit(
      result.fold(
        (Failure failure) => OrderChatLoadFailure(failure.displayMessage),
        (OrderChatPage page) {
          _markSynced(page.messages);
          return OrderChatLoaded(
            messages: _merge(const <OrderMessage>[], page.messages),
            canSend: page.canSend,
            customerName: page.customerName,
            hasOlder: page.hasMore,
          );
        },
      ),
    );
  }

  Future<void> retry() async {
    final int? orderId = _orderId;
    if (orderId != null) await load(orderId);
  }

  /// Fetches what arrived since the last read, and whether sending is still
  /// allowed. For live events, polling and reconnects: failures stay quiet
  /// (the next one retries), and a failed first load is recovered.
  Future<void> sync() async {
    final int? orderId = _orderId;
    if (orderId == null || state is OrderChatLoading) return;
    if (state is OrderChatLoadFailure) return load(orderId);
    if (_isSyncing) {
      // The read in flight may have missed what this call is about.
      _syncAgain = true;
      return;
    }
    _isSyncing = true;
    try {
      do {
        _syncAgain = false;
        await _pullNewer(orderId);
      } while (_syncAgain && !isClosed);
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _pullNewer(int orderId) async {
    bool hasNext = true;
    while (hasNext) {
      final int? afterId = _syncedId;
      final int generation = _generation;
      final Either<Failure, OrderChatPage> result = await _repository
          .getMessages(orderId, afterId: afterId);
      final OrderChatState latest = state;
      if (isClosed || generation != _generation || latest is! OrderChatLoaded) {
        return;
      }
      hasNext = result.fold((_) => false, (OrderChatPage page) {
        _markSynced(page.messages);
        emit(
          latest.copyWith(
            messages: _merge(latest.messages, page.messages),
            canSend: page.canSend,
            customerName: page.customerName,
            // The chat was empty: this was a read of its newest page.
            hasOlder: afterId == null ? page.hasMore : null,
          ),
        );
        // Must move forward, or a repeated page would loop forever.
        return afterId != null && page.hasMore && _syncedId != afterId;
      });
    }
  }

  /// Prepends the page before the oldest message. Does nothing after a
  /// failure unless [retry].
  Future<void> loadOlder({bool retry = false}) async {
    final int? orderId = _orderId;
    final OrderChatState current = state;
    if (orderId == null ||
        current is! OrderChatLoaded ||
        current.messages.isEmpty ||
        !current.hasOlder ||
        current.isLoadingOlder ||
        (current.loadOlderFailed && !retry)) {
      return;
    }

    final int generation = _generation;
    emit(current.copyWith(isLoadingOlder: true, loadOlderFailed: false));
    final Either<Failure, OrderChatPage> result = await _repository.getMessages(
      orderId,
      beforeId: current.messages.first.id,
    );
    final OrderChatState latest = state;
    if (isClosed || generation != _generation || latest is! OrderChatLoaded) {
      return;
    }
    emit(
      result.fold(
        (_) => latest.copyWith(isLoadingOlder: false, loadOlderFailed: true),
        (OrderChatPage page) => latest.copyWith(
          messages: _merge(latest.messages, page.messages),
          hasOlder: page.hasMore,
          isLoadingOlder: false,
        ),
      ),
    );
  }

  /// Sends text, a photo or both; does nothing when there is neither.
  Future<void> send({String body = '', String? imagePath}) async {
    final int? orderId = _orderId;
    final OrderChatState current = state;
    if (orderId == null ||
        current is! OrderChatLoaded ||
        current.isSending ||
        !current.canSend ||
        (body.trim().isEmpty && imagePath == null)) {
      return;
    }

    emit(current.copyWith(isSending: true));
    final Either<Failure, OrderMessage> result = await _repository.sendMessage(
      orderId,
      body: body,
      imagePath: imagePath,
    );
    final OrderChatState latest = state;
    if (isClosed || latest is! OrderChatLoaded) return;

    result.fold(
      (Failure failure) {
        emit(
          latest.copyWith(
            isSending: false,
            canSend: failure is ConflictFailure ? false : null,
            notice: switch (failure) {
              ConflictFailure() => ChatClosedNotice(),
              ChatRateLimitedFailure() => ChatRateLimitedNotice(),
              ChatImageTooLargeFailure() => ChatImageTooLargeNotice(),
              _ => ChatSendFailedNotice(failure.displayMessage),
            },
          ),
        );
        // The answer was lost, not necessarily the message: show it if it
        // landed, so it isn't sent twice.
        if (failure is NetworkFailure) unawaited(sync());
      },
      (OrderMessage message) => emit(
        latest.copyWith(
          messages: _merge(latest.messages, <OrderMessage>[message]),
          isSending: false,
          notice: ChatMessageSentNotice(),
        ),
      ),
    );
  }

  /// The photo of [message], or `null` when it couldn't be loaded.
  Future<Uint8List?> loadImage(OrderMessage message) async =>
      (await _repository.getImage(
        message,
      )).fold((_) => null, (Uint8List bytes) => bytes);

  void _markSynced(List<OrderMessage> messages) {
    for (final OrderMessage message in messages) {
      if (message.id > (_syncedId ?? 0)) _syncedId = message.id;
    }
  }

  /// Both lists as one, without repeats, oldest first.
  static List<OrderMessage> _merge(
    List<OrderMessage> shown,
    List<OrderMessage> fetched,
  ) {
    final Map<int, OrderMessage> byId = <int, OrderMessage>{
      for (final OrderMessage message in shown) message.id: message,
      for (final OrderMessage message in fetched) message.id: message,
    };
    return byId.values.toList()
      ..sort((OrderMessage a, OrderMessage b) => a.id.compareTo(b.id));
  }
}
