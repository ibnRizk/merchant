import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/features/notifications/domain/entities/app_notification.dart';
import 'package:ssm_merchant/features/notifications/domain/entities/notifications_page.dart';
import 'package:ssm_merchant/features/order_chat/presentation/cubit/chat_unread/chat_unread_cubit.dart';

import '../../notifications/notifications_fakes.dart';

AppNotification _chat(String id, {int orderId = 5, bool isRead = false}) =>
    AppNotification(
      id: id,
      title: '',
      body: '',
      kind: NotificationKind.message,
      type: 'ssm.order.message',
      orderId: orderId,
      isRead: isRead,
    );

void main() {
  late FakeNotificationsRepository notifications;
  late ChatUnreadCubit cubit;

  setUp(() {
    notifications = FakeNotificationsRepository()
      ..pages[1] = Right<Failure, NotificationsPage>(
        NotificationsPage(
          items: <AppNotification>[
            _chat('a'),
            _chat('b'),
            _chat('read', isRead: true),
            _chat('other-order', orderId: 6),
            notification('order-update', orderId: 5),
          ],
          hasMore: false,
        ),
      );
    cubit = ChatUnreadCubit(notifications: notifications, orderId: 5);
  });

  tearDown(() => cubit.close());

  test("counts only this order's unread messages", () async {
    await cubit.refresh();

    expect(cubit.state, 2);
  });

  test('a failed refresh keeps the last count', () async {
    await cubit.refresh();
    notifications.pages[1] = const Left<Failure, NotificationsPage>(
      NetworkFailure(message: 'offline'),
    );

    await cubit.refresh();

    expect(cubit.state, 2);
  });

  test('markRead clears the count and marks only those read', () async {
    await cubit.refresh();

    await cubit.markRead();

    expect(cubit.state, 0);
    expect(notifications.markedIds, <String>['a', 'b']);
  });

  test('markRead finishes after the cubit closes', () async {
    final Future<void> marking = cubit.markRead();
    await cubit.close();

    await marking;

    expect(notifications.markedIds, <String>['a', 'b']);
  });
}
