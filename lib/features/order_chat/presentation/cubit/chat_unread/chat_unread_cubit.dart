import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../core/services/push/push_target.dart';
import '../../../../../core/utils/log_utils.dart';
import '../../../../notifications/domain/entities/app_notification.dart';
import '../../../../notifications/domain/entities/notifications_page.dart';
import '../../../../notifications/domain/repos/notifications_repository.dart';

/// How many customer messages of one order are unread.
///
/// The chat API has no count, and reading the chat to find out would mark it
/// read. Every customer message is also filed in the inbox, so the count is
/// the order's unread message notifications there (among the newest page).
class ChatUnreadCubit extends Cubit<int> {
  final NotificationsRepository _notifications;
  final int _orderId;

  /// Bumped on every read and on [markRead], so an older answer can't bring
  /// back a cleared count.
  int _generation = 0;

  ChatUnreadCubit({
    required NotificationsRepository notifications,
    required int orderId,
  }) : _notifications = notifications,
       _orderId = orderId,
       super(0);

  /// A failure keeps the last count: a badge is no place for an error, and
  /// the next refresh corrects it.
  Future<void> refresh() async {
    final int generation = ++_generation;
    final List<AppNotification>? unread = await _unread();
    if (isClosed || generation != _generation || unread == null) return;
    emit(unread.length);
  }

  /// The merchant is in the chat: clears the count and marks the order's
  /// message notifications read. Finishes even if the cubit closes first.
  Future<void> markRead() async {
    ++_generation;
    if (!isClosed) emit(0);
    for (final AppNotification notification
        in await _unread() ?? const <AppNotification>[]) {
      final Either<Failure, Unit> result = await _notifications.markAsRead(
        notification.id,
      );
      result.fold(
        (Failure failure) =>
            Log.w('Marking a chat notification failed: ${failure.message}'),
        (_) {},
      );
    }
    // A refresh meanwhile may have counted some of them.
    ++_generation;
    if (!isClosed) emit(0);
  }

  Future<List<AppNotification>?> _unread() async {
    final Either<Failure, NotificationsPage> result = await _notifications
        .getNotifications();
    return result.fold(
      (Failure failure) {
        Log.w('Unread chat messages failed: ${failure.message}');
        return null;
      },
      (NotificationsPage page) => <AppNotification>[
        for (final AppNotification n in page.items)
          if (!n.isRead && n.target == OrderChatPushTarget(_orderId)) n,
      ],
    );
  }
}
