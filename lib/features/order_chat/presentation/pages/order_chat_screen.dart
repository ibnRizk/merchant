import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/locale_cubit.dart';
import '../../../../core/realtime/realtime_event.dart';
import '../../../../core/services/push/active_chat.dart';
import '../../../../core/utils/bidi_text.dart';
import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/back_title_bar.dart';
import '../../../../core/widgets/brand_snack_bar.dart';
import '../../../../core/widgets/load_more_footer.dart';
import '../../../../core/widgets/realtime_listener.dart';
import '../../../../core/widgets/refresh_poller.dart';
import '../../../../core/widgets/status_views.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/order_message.dart';
import '../cubit/chat_unread/chat_unread_cubit.dart';
import '../cubit/order_chat/order_chat_cubit.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_composer.dart';

/// The chat with the customer inside one order. [OrderChatCubit] and
/// [ChatUnreadCubit] are provided by the route.
class OrderChatScreen extends StatefulWidget {
  const OrderChatScreen({super.key, required this.orderId});

  final int orderId;

  @override
  State<OrderChatScreen> createState() => _OrderChatScreenState();
}

class _OrderChatScreenState extends State<OrderChatScreen> {
  /// How close to the oldest message the page before it starts loading.
  static const double _loadOlderThreshold = 400;

  final ScrollController _scrollController = ScrollController();
  final ActiveChat _activeChat = ServiceLocator.instance<ActiveChat>();

  /// Kept so dispose doesn't look it up in a deactivated tree.
  late final ChatUnreadCubit _unread = context.read<ChatUnreadCubit>();

  /// No route covers the chat.
  bool _isOnTop = false;

  OrderChatCubit get _cubit => context.read<OrderChatCubit>();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _unread.markRead();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Runs again whenever a route covers or uncovers this one.
    final bool isOnTop = ModalRoute.of(context)?.isCurrent ?? true;
    if (isOnTop == _isOnTop) return;
    _isOnTop = isOnTop;
    if (isOnTop) {
      _activeChat.show(widget.orderId);
      // Events were skipped while covered.
      _cubit.sync();
    } else {
      _activeChat.hide(widget.orderId);
    }
  }

  @override
  void dispose() {
    _activeChat.hide(widget.orderId);
    // Messages that arrived while the chat was open were read in it.
    _unread.markRead();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < _loadOlderThreshold) {
      _cubit.loadOlder();
    }
  }

  /// Fetching marks messages as read, so only while they can be seen.
  bool _shouldSync(RealtimeEvent event) {
    final AppLifecycleState? lifecycle = WidgetsBinding.instance.lifecycleState;
    return _isOnTop &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed) &&
        event.concernsOrderChat(widget.orderId);
  }

  static bool _hasNewNotice(OrderChatState previous, OrderChatState current) =>
      current is OrderChatLoaded &&
      current.notice != null &&
      (previous is! OrderChatLoaded ||
          !identical(previous.notice, current.notice));

  void _onNotice(BuildContext context, OrderChatState state) {
    final OrderChatNotice? notice = state is OrderChatLoaded
        ? state.notice
        : null;
    final String? message = switch (notice) {
      ChatClosedNotice() => Strings.chatClosed,
      ChatRateLimitedNotice() => Strings.chatRateLimited,
      ChatImageTooLargeNotice() => Strings.chatImageTooLarge,
      ChatSendFailedNotice(:final String message) => message,
      ChatMessageSentNotice() || null => null,
    };
    if (message != null) {
      showBrandSnackBar(context, message, isError: true);
    } else if (_scrollController.hasClients) {
      // Sent: show it, at the bottom.
      _scrollController.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleCubit>();
    return Scaffold(
      backgroundColor: context.colors.background,
      body: BlocListener<OrderChatCubit, OrderChatState>(
        listenWhen: _hasNewNotice,
        listener: _onNotice,
        child: RealtimeListener(
          when: _shouldSync,
          onEvent: _cubit.sync,
          child: RefreshPoller(
            onRefresh: _cubit.sync,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: _ChatTitle(orderId: widget.orderId),
                  ),
                  Expanded(
                    child: BlocBuilder<OrderChatCubit, OrderChatState>(
                      builder: _buildMessages,
                    ),
                  ),
                  const _ChatFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessages(BuildContext context, OrderChatState state) =>
      switch (state) {
        OrderChatLoading() => const SectionLoadingView(),
        OrderChatLoadFailure(:final String message) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: RetryErrorView(message: message, onRetry: _cubit.retry),
        ),
        OrderChatLoaded(:final List<OrderMessage> messages)
            when messages.isEmpty =>
          const _EmptyChat(),
        OrderChatLoaded(:final List<OrderMessage> messages) => ListView.builder(
          controller: _scrollController,
          // Newest at the bottom, where the list starts.
          reverse: true,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          // One extra slot, above the oldest, for the older page.
          itemCount: messages.length + 1,
          itemBuilder: (_, int index) {
            if (index == messages.length) {
              return LoadMoreFooter(
                hasMore: state.hasOlder,
                isLoadingMore: state.isLoadingOlder,
                loadMoreFailed: state.loadOlderFailed,
                onLoadMore: () => _cubit.loadOlder(retry: true),
              );
            }
            final OrderMessage message = messages[messages.length - 1 - index];
            return ChatBubble(
              key: ValueKey<int>(message.id),
              message: message,
              loadImage: _cubit.loadImage,
            );
          },
        ),
      };
}

/// The customer's name once known, and the order's number.
class _ChatTitle extends StatelessWidget {
  const _ChatTitle({required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<OrderChatCubit, OrderChatState, String>(
        selector: (OrderChatState state) =>
            state is OrderChatLoaded ? state.customerName : '',
        builder: (BuildContext context, String name) => BackTitleBar(
          title: name.isEmpty ? Strings.chatWithCustomer : name.bidiIsolated,
          trailing: Text(
            '#$orderId'.ltrIsolated,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: context.colors.textSecondary,
            ),
          ),
        ),
      );
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat();

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      Strings.chatEmpty,
      style: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 14,
        color: context.colors.textSecondary,
      ),
    ),
  );
}

/// The composer, or a note that the chat is closed.
class _ChatFooter extends StatelessWidget {
  const _ChatFooter();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<
        OrderChatCubit,
        OrderChatState,
        ({bool canSend, bool isSending})?
      >(
        selector: (OrderChatState state) => state is OrderChatLoaded
            ? (canSend: state.canSend, isSending: state.isSending)
            : null,
        builder:
            (BuildContext context, ({bool canSend, bool isSending})? view) =>
                switch (view) {
                  null => const SizedBox.shrink(),
                  (canSend: true, :final bool isSending) => ChatComposer(
                    isSending: isSending,
                  ),
                  _ => const _ClosedBar(),
                },
      );
}

class _ClosedBar extends StatelessWidget {
  const _ClosedBar();

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.lock_outline_rounded,
            size: 18,
            color: colors.textSecondary,
          ),
          const SizedBox(width: 8),
          Text(
            Strings.chatClosed,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
