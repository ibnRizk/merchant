import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/locale/locale_cubit.dart';
import '../../../../config/routes/app_routes.dart';
import '../../../../core/utils/price_format.dart';
import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/brand_snack_bar.dart';
import '../../../../core/realtime/realtime_event.dart';
import '../../../../core/widgets/realtime_listener.dart';
import '../../../../core/widgets/refresh_poller.dart';
import '../../../../core/widgets/status_views.dart';
import '../../../notifications/presentation/cubit/unread_count/unread_count_cubit.dart';
import '../../../notifications/presentation/widgets/notifications_bell.dart';
import '../../../profile/presentation/cubit/profile/profile_cubit.dart';
import '../../../pharmacy/presentation/cubit/requests/pharmacy_requests_cubit.dart';
import '../../../pharmacy/presentation/widgets/pharmacy_requests_attention_card.dart';
import '../../../store_requests/presentation/cubit/requests/store_requests_cubit.dart';
import '../../../store_requests/presentation/widgets/store_requests_attention_card.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/entities/greeting_period.dart';
import '../cubit/analytics/analytics_cubit.dart';
import '../cubit/dashboard/dashboard_cubit.dart';
import '../cubit/store_status/store_status_cubit.dart';
import '../widgets/analytics_section.dart';
import '../widgets/attention_section_header.dart';
import '../widgets/home_header.dart';
import '../widgets/needs_attention_list.dart';
import '../widgets/stats_grid.dart';
import '../widgets/store_status_bar.dart';

/// Merchant dashboard, the "الرئيسية" tab of [MainScaffold]. The store name
/// comes from [ProfileCubit]; [DashboardCubit] and [StoreStatusCubit] (the
/// availability button) are provided by the home route.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Also re-reads the availability: in `schedule` mode, whether orders are
  /// accepted changes with the clock.
  void _poll() {
    context.read<DashboardCubit>().poll();
    context.read<StoreStatusCubit>().load();
  }

  Future<void> _openOrders(String routeName) async {
    final DashboardCubit dashboard = context.read<DashboardCubit>();
    await context.pushNamed(routeName);
    // Orders may have been accepted or moved on that screen.
    if (!dashboard.isClosed) dashboard.refresh();
  }

  static bool _isPharmacy(ProfileState state) =>
      state is ProfileReady &&
      (state.profile.store?.category?.isPharmacy ?? false);

  /// A store whose category orders by request (`ordering_mode: request`),
  /// other than a pharmacy. Its orders still come on `current-orders` once
  /// a customer accepts a price.
  static bool _usesStoreRequests(ProfileState state) =>
      state is ProfileReady &&
      (state.profile.store?.category?.usesStoreRequests ?? false);

  Future<void> _openStoreRequests() async {
    final StoreRequestsCubit requests = context.read<StoreRequestsCubit>();
    final DashboardCubit dashboard = context.read<DashboardCubit>();
    await context.pushNamed(AppRoutes.storeRequestsName);
    // Requests were probably priced or declined there, and an accepted one
    // is now an order.
    if (!requests.isClosed) requests.refresh();
    if (!dashboard.isClosed) dashboard.refresh();
  }

  Future<void> _openPharmacyRequests() async {
    final PharmacyRequestsCubit requests = context
        .read<PharmacyRequestsCubit>();
    await context.pushNamed(AppRoutes.pharmacyRequestsName);
    // Requests were probably priced or declined there.
    if (!requests.isClosed) requests.refresh();
  }

  Future<void> _openNotifications() async {
    final UnreadCountCubit unread = context.read<UnreadCountCubit>();
    await context.pushNamed(AppRoutes.notificationsName);
    // Notifications were probably read there.
    if (!unread.isClosed) unread.refresh();
  }

  Future<void> _refresh() async {
    final ProfileCubit profile = context.read<ProfileCubit>();
    if (profile.state is ProfileLoadFailure) profile.loadProfile();
    await Future.wait(<Future<void>>[
      context.read<StoreStatusCubit>().load(),
      context.read<DashboardCubit>().refresh(),
      context.read<AnalyticsCubit>().refresh(),
      // Only a pharmacy's card exists, and only it may call the endpoint.
      if (_isPharmacy(profile.state))
        context.read<PharmacyRequestsCubit>().refresh(),
      if (_usesStoreRequests(profile.state))
        context.read<StoreRequestsCubit>().refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    // Labels come from the global `Strings.*.tr`, so a language switch has
    // to rebuild this screen for them to refresh.
    context.watch<LocaleCubit>();

    return MultiBlocListener(
      listeners: [
        BlocListener<StoreStatusCubit, StoreStatusState>(
          listenWhen: (StoreStatusState previous, StoreStatusState current) =>
              current.failure != null &&
              !identical(previous.failure, current.failure),
          listener: (BuildContext context, StoreStatusState state) =>
              showBrandSnackBar(context, state.failure!.message, isError: true),
        ),
        BlocListener<DashboardCubit, DashboardState>(
          listenWhen: (DashboardState previous, DashboardState current) =>
              current is DashboardLoaded &&
              current.refreshFailure != null &&
              (previous is! DashboardLoaded ||
                  !identical(previous.refreshFailure, current.refreshFailure)),
          listener: (BuildContext context, DashboardState state) =>
              showBrandSnackBar(
                context,
                (state as DashboardLoaded).refreshFailure!.message,
                isError: true,
              ),
        ),
      ],
      child: RealtimeListener(
        when: (RealtimeEvent event) => event.affectsOrders,
        onEvent: context.read<DashboardCubit>().poll,
        child: RefreshPoller(
          onRefresh: _poll,
          child: SafeArea(
            bottom: false,
            child: RefreshIndicator(
              onRefresh: _refresh,
              color: context.colors.primary,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: <Widget>[
                  BlocSelector<ProfileCubit, ProfileState, String>(
                    selector: (ProfileState state) => state is ProfileReady
                        ? state.profile.store?.name ?? ''
                        : '',
                    builder: (BuildContext context, String storeName) =>
                        HomeHeader(
                          greeting: switch (GreetingPeriod.of(DateTime.now())) {
                            GreetingPeriod.morning => Strings.goodMorning,
                            GreetingPeriod.evening => Strings.goodEvening,
                          },
                          storeName: storeName,
                          action: BlocBuilder<UnreadCountCubit, int>(
                            builder: (BuildContext context, int unread) =>
                                NotificationsBell(
                                  unreadCount: unread,
                                  onTap: _openNotifications,
                                ),
                          ),
                        ),
                  ),
                  const SizedBox(height: 20),
                  BlocBuilder<StoreStatusCubit, StoreStatusState>(
                    builder: (BuildContext context, StoreStatusState state) =>
                        StoreStatusBar(
                          availability: state.availability,
                          isUpdating: state.isUpdating,
                          loadFailed: state.loadFailed,
                          onModeChanged: context
                              .read<StoreStatusCubit>()
                              .setMode,
                          onRetry: context.read<StoreStatusCubit>().load,
                        ),
                  ),
                  const SizedBox(height: 20),
                  BlocBuilder<DashboardCubit, DashboardState>(
                    builder: _buildDashboard,
                  ),
                  const SizedBox(height: 28),
                  const AnalyticsSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, DashboardState state) {
    final DashboardStats? stats = state is DashboardLoaded ? state.stats : null;
    // A dash while loading or failed, rather than a misleading zero.
    String figure(num? value) => value == null ? '–' : '$value';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        StatsGrid(
          ordersToday: figure(stats?.ordersToday),
          newOrders: figure(stats?.newOrders),
          revenueToday: stats == null ? '–' : formatPrice(stats.revenueToday),
          preparingOrders: figure(stats?.processingOrders),
        ),
        const SizedBox(height: 28),
        AttentionSectionHeader(
          title: Strings.needsAttention,
          actionLabel: Strings.viewAll,
          onActionTap: () => _openOrders(AppRoutes.newOrdersName),
        ),
        const SizedBox(height: 12),
        // Prescription requests come first: they wait on the pharmacist, and
        // used to sit below the analytics where they went unnoticed.
        BlocSelector<ProfileCubit, ProfileState, bool>(
          selector: _isPharmacy,
          builder: (BuildContext context, bool isPharmacy) => isPharmacy
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: PharmacyRequestsAttentionCard(
                    onOpen: _openPharmacyRequests,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        // Customer requests wait on the store's price before they become
        // orders, so they come first too.
        BlocSelector<ProfileCubit, ProfileState, bool>(
          selector: _usesStoreRequests,
          builder: (BuildContext context, bool usesRequests) => usesRequests
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: StoreRequestsAttentionCard(
                    onOpen: _openStoreRequests,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        switch (state) {
          DashboardLoading() => const SectionLoadingView(height: 120),
          DashboardLoadFailure(:final message) => RetryErrorView(
            message: message,
            onRetry: context.read<DashboardCubit>().load,
          ),
          DashboardLoaded(:final stats) => NeedsAttentionList(
            stats: stats,
            onOpenNewOrders: () => _openOrders(AppRoutes.newOrdersName),
            onOpenActiveOrders: () => _openOrders(AppRoutes.activeOrdersName),
          ),
        },
      ],
    );
  }
}
