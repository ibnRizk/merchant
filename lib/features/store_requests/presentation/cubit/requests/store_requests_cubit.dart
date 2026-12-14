import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure_message.dart';
import '../../../domain/entities/store_request.dart';
import '../../../domain/repos/store_requests_repository.dart';
import 'store_requests_state.dart';

export 'store_requests_state.dart';

/// The store's request inbox (`GET /vendor/store-requests`), page by page.
class StoreRequestsCubit extends Cubit<StoreRequestsState> {
  final StoreRequestsRepository _repository;

  /// Bumped on every first-page fetch, so an older response (or a page
  /// loaded for an older list) can't overwrite a newer one.
  int _generation = 0;

  StoreRequestsCubit({required StoreRequestsRepository repository})
    : _repository = repository,
      super(const StoreRequestsLoading());

  Future<void> load() async {
    final int generation = ++_generation;
    emit(const StoreRequestsLoading());
    final result = await _repository.getRequests();
    if (isClosed || generation != _generation) return;

    emit(
      result.fold(
        (failure) => StoreRequestsLoadFailure(failure.displayMessage),
        (StoreRequestsPage page) => StoreRequestsLoaded(
          requests: page.requests,
          page: page.page,
          hasMore: page.hasMore,
        ),
      ),
    );
  }

  /// Re-reads the first page, keeping the current list on screen until it
  /// arrives. For pull-to-refresh, polling and live updates.
  Future<void> refresh() async {
    final StoreRequestsState current = state;
    if (current is! StoreRequestsLoaded) return load();

    final int generation = ++_generation;
    final result = await _repository.getRequests();
    final StoreRequestsState latest = state;
    if (isClosed ||
        generation != _generation ||
        latest is! StoreRequestsLoaded) {
      return;
    }

    emit(
      result.fold(
        (failure) => latest.copyWith(
          refreshFailure: StoreRequestsRefreshFailure(failure.displayMessage),
        ),
        (StoreRequestsPage page) => StoreRequestsLoaded(
          requests: page.requests,
          page: page.page,
          hasMore: page.hasMore,
        ),
      ),
    );
  }

  /// Appends the next page. Requests already listed (the list shifted as
  /// new ones arrived) are not repeated.
  Future<void> loadMore() async {
    final StoreRequestsState current = state;
    if (current is! StoreRequestsLoaded ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }

    final int generation = _generation;
    emit(current.copyWith(isLoadingMore: true, loadMoreFailed: false));
    final result = await _repository.getRequests(page: current.page + 1);
    final StoreRequestsState latest = state;
    if (isClosed ||
        generation != _generation ||
        latest is! StoreRequestsLoaded) {
      return;
    }

    emit(
      result.fold(
        (_) => latest.copyWith(isLoadingMore: false, loadMoreFailed: true),
        (StoreRequestsPage page) {
          final Set<int> listed = <int>{
            for (final StoreRequest request in latest.requests) request.id,
          };
          return latest.copyWith(
            requests: <StoreRequest>[
              ...latest.requests,
              for (final StoreRequest request in page.requests)
                if (!listed.contains(request.id)) request,
            ],
            page: page.page,
            hasMore: page.hasMore,
            isLoadingMore: false,
          );
        },
      ),
    );
  }
}
