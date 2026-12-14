import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/realtime/realtime_event.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/action_card.dart';
import '../../../../core/widgets/realtime_listener.dart';
import '../../../../core/widgets/refresh_poller.dart';
import '../cubit/requests/store_requests_cubit.dart';

/// The home "needs your attention" entry for customer requests, shown to
/// stores that order by request. Its badge counts the requests waiting for
/// a price ("طلبات محتاجة تسعير"), and it stays current on its own (poll,
/// resume, realtime). Always tappable, even while loading or after a failed
/// load, so the way to the requests never disappears.
///
/// Expects a [StoreRequestsCubit] above it and loads it on first build.
class StoreRequestsAttentionCard extends StatefulWidget {
  const StoreRequestsAttentionCard({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  State<StoreRequestsAttentionCard> createState() =>
      _StoreRequestsAttentionCardState();
}

class _StoreRequestsAttentionCardState
    extends State<StoreRequestsAttentionCard> {
  @override
  void initState() {
    super.initState();
    context.read<StoreRequestsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final StoreRequestsCubit cubit = context.read<StoreRequestsCubit>();
    return RealtimeListener(
      when: (RealtimeEvent event) => event.affectsStoreRequests,
      onEvent: cubit.refresh,
      child: RefreshPoller(
        onRefresh: cubit.refresh,
        child: BlocSelector<StoreRequestsCubit, StoreRequestsState, int>(
          selector: (StoreRequestsState state) =>
              state is StoreRequestsLoaded ? state.awaitingPriceCount : 0,
          builder: (BuildContext context, int waiting) => ActionCard(
            title: waiting > 0
                ? Strings.storeRequestsAwaitingPrice
                : Strings.storeRequestsTitle,
            subtitle: waiting > 0
                ? '$waiting ${Strings.storeRequestsWaitingForPrice}'
                : Strings.storeRequestsShortcutSubtitle,
            actionLabel: Strings.view,
            badgeCount: waiting,
            onTap: widget.onOpen,
          ),
        ),
      ),
    );
  }
}
