import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/locale/locale_cubit.dart';
import '../../../../config/routes/app_routes.dart';
import '../../../../core/realtime/realtime_event.dart';
import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/back_title_bar.dart';
import '../../../../core/widgets/brand_snack_bar.dart';
import '../../../../core/widgets/load_more_footer.dart';
import '../../../../core/widgets/no_data_found.dart';
import '../../../../core/widgets/realtime_listener.dart';
import '../../../../core/widgets/status_views.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../domain/entities/store_request.dart';
import '../cubit/requests/store_requests_cubit.dart';
import '../widgets/store_request_card.dart';

/// The store's customer requests, newest first: those waiting for a price
/// ("طلبات محتاجة تسعير"), then the rest. [StoreRequestsCubit] is provided
/// by the route.
class StoreRequestsScreen extends StatelessWidget {
  const StoreRequestsScreen({super.key});

  Future<void> _open(BuildContext context, StoreRequest request) async {
    final StoreRequestsCubit cubit = context.read<StoreRequestsCubit>();
    await context.pushNamed(
      AppRoutes.storeRequestName,
      pathParameters: <String, String>{'id': '${request.id}'},
    );
    // It was probably priced or rejected there.
    if (!cubit.isClosed) cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleCubit>();
    final StoreRequestsCubit cubit = context.read<StoreRequestsCubit>();

    return Scaffold(
      backgroundColor: context.colors.background,
      body: BlocListener<StoreRequestsCubit, StoreRequestsState>(
        listenWhen: (StoreRequestsState previous, StoreRequestsState current) =>
            current is StoreRequestsLoaded &&
            current.refreshFailure != null &&
            !identical(
              previous is StoreRequestsLoaded ? previous.refreshFailure : null,
              current.refreshFailure,
            ),
        listener: (BuildContext context, StoreRequestsState state) =>
            showBrandSnackBar(
              context,
              (state as StoreRequestsLoaded).refreshFailure!.message,
              isError: true,
            ),
        child: RealtimeListener(
          when: (RealtimeEvent event) => event.affectsStoreRequests,
          onEvent: () => cubit.refresh(),
          child: SafeArea(
            child: RefreshIndicator(
              onRefresh: cubit.refresh,
              color: context.colors.primary,
              child: BlocBuilder<StoreRequestsCubit, StoreRequestsState>(
                builder: (BuildContext context, StoreRequestsState state) =>
                    ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      children: <Widget>[
                        BackTitleBar(title: Strings.storeRequestsTitle),
                        const SizedBox(height: 20),
                        ...switch (state) {
                          StoreRequestsLoading() => <Widget>[
                            const SectionLoadingView(),
                          ],
                          StoreRequestsLoadFailure(:final message) => <Widget>[
                            RetryErrorView(
                              message: message,
                              onRetry: cubit.load,
                            ),
                          ],
                          StoreRequestsLoaded(:final requests)
                              when requests.isEmpty =>
                            <Widget>[
                              NoDataFound(text: Strings.noStoreRequests),
                            ],
                          StoreRequestsLoaded() => <Widget>[
                            ..._section(
                              context,
                              Strings.storeRequestsAwaitingPrice,
                              state.awaitingPrice,
                            ),
                            ..._section(
                              context,
                              Strings.storeRequestsOthers,
                              state.others,
                            ),
                            LoadMoreFooter(
                              hasMore: state.hasMore,
                              isLoadingMore: state.isLoadingMore,
                              loadMoreFailed: state.loadMoreFailed,
                              onLoadMore: cubit.loadMore,
                            ),
                          ],
                        },
                      ],
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _section(
    BuildContext context,
    String title,
    List<StoreRequest> requests,
  ) => <Widget>[
    if (requests.isNotEmpty) ...<Widget>[
      SectionTitle('$title (${requests.length})'),
      const SizedBox(height: 10),
      for (final StoreRequest request in requests)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: StoreRequestCard(
            key: ValueKey<int>(request.id),
            request: request,
            onTap: () => _open(context, request),
          ),
        ),
      const SizedBox(height: 8),
    ],
  ];
}
