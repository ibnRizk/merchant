import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_routes.dart';
import '../../../../core/realtime/realtime_event.dart';
import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/realtime_listener.dart';
import '../../../../core/widgets/refresh_poller.dart';
import '../cubit/chat_unread/chat_unread_cubit.dart';

/// "Chat with customer" on the order details, with the unread count.
/// [ChatUnreadCubit] is provided by the route.
class OrderChatButton extends StatelessWidget {
  const OrderChatButton({super.key, required this.orderId});

  final int orderId;

  Future<void> _open(BuildContext context) async {
    final ChatUnreadCubit unread = context.read<ChatUnreadCubit>();
    await context.pushNamed(
      AppRoutes.orderChatName,
      pathParameters: <String, String>{'id': '$orderId'},
    );
    // Everything that arrived meanwhile was read in the chat.
    if (!unread.isClosed) await unread.markRead();
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final ChatUnreadCubit unread = context.read<ChatUnreadCubit>();
    return RealtimeListener(
      // The count comes from the inbox (see [ChatUnreadCubit]).
      when: (RealtimeEvent event) =>
          event.affectsNotifications ||
          event.type == RealtimeEventType.orderMessageCreated,
      onEvent: unread.refresh,
      child: RefreshPoller(
        interval: const Duration(seconds: 30),
        onRefresh: unread.refresh,
        child: SizedBox(
          height: 50,
          child: OutlinedButton(
            onPressed: () => _open(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.primary,
              backgroundColor: colors.surface,
              side: BorderSide(color: colors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(Icons.chat_bubble_outline_rounded, size: 20),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    Strings.chatWithCustomer,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                BlocBuilder<ChatUnreadCubit, int>(
                  builder: (_, int count) => count == 0
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsetsDirectional.only(start: 8),
                          child: Badge(
                            backgroundColor: colors.error,
                            textColor: Colors.white,
                            label: Text(count > 99 ? '99+' : '$count'),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
