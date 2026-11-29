import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/realtime/realtime_event.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/action_card.dart';
import '../../../../core/widgets/realtime_listener.dart';
import '../../../../core/widgets/refresh_poller.dart';
import '../cubit/requests/pharmacy_requests_cubit.dart';

/// The home "needs your attention" entry for prescription requests, shown to
/// pharmacies only. Its badge counts the requests still waiting for a price,
/// and it stays current on its own (poll, resume, realtime). The card is
/// always tappable, even while loading or after a failed load, so the way to
/// the requests never disappears.
///
/// Expects a [PharmacyRequestsCubit] above it and loads it on first build.
class PharmacyRequestsAttentionCard extends StatefulWidget {
  const PharmacyRequestsAttentionCard({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  State<PharmacyRequestsAttentionCard> createState() =>
      _PharmacyRequestsAttentionCardState();
}

class _PharmacyRequestsAttentionCardState
    extends State<PharmacyRequestsAttentionCard> {
  @override
  void initState() {
    super.initState();
    context.read<PharmacyRequestsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final PharmacyRequestsCubit cubit = context.read<PharmacyRequestsCubit>();
    return RealtimeListener(
      when: (RealtimeEvent event) => event.affectsPharmacy,
      onEvent: cubit.refresh,
      child: RefreshPoller(
        onRefresh: cubit.refresh,
        child: BlocSelector<PharmacyRequestsCubit, PharmacyRequestsState, int>(
          selector: (PharmacyRequestsState state) =>
              state is PharmacyRequestsLoaded ? state.awaitingPriceCount : 0,
          builder: (BuildContext context, int waiting) => ActionCard(
            title: Strings.pharmacyRequestsTitle,
            subtitle: waiting > 0
                ? '$waiting ${Strings.pharmacyWaitingForPrice}'
                : Strings.pharmacyShortcutSubtitle,
            actionLabel: Strings.view,
            badgeCount: waiting,
            onTap: widget.onOpen,
          ),
        ),
      ),
    );
  }
}
