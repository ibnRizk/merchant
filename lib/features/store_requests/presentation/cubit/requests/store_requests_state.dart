import '../../../domain/entities/store_request.dart';

sealed class StoreRequestsState {
  const StoreRequestsState();
}

final class StoreRequestsLoading extends StoreRequestsState {
  const StoreRequestsLoading();
}

final class StoreRequestsLoadFailure extends StoreRequestsState {
  final String message;

  const StoreRequestsLoadFailure(this.message);
}

final class StoreRequestsLoaded extends StoreRequestsState {
  /// Every page loaded so far, newest first.
  final List<StoreRequest> requests;

  /// The last page loaded.
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final bool loadMoreFailed;

  /// Set when a refresh failed; the list stays. A new instance per
  /// failure, so a listener can tell it apart.
  final StoreRequestsRefreshFailure? refreshFailure;

  StoreRequestsLoaded({
    required this.requests,
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
    this.refreshFailure,
  });

  /// "طلبات محتاجة تسعير": what the merchant has to act on.
  late final List<StoreRequest> awaitingPrice = <StoreRequest>[
    for (final StoreRequest request in requests)
      if (request.status.awaitsPrice) request,
  ];

  /// Priced, converted or closed.
  late final List<StoreRequest> others = <StoreRequest>[
    for (final StoreRequest request in requests)
      if (!request.status.awaitsPrice) request,
  ];

  int get awaitingPriceCount => awaitingPrice.length;

  /// [refreshFailure] is not carried over.
  StoreRequestsLoaded copyWith({
    List<StoreRequest>? requests,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    bool? loadMoreFailed,
    StoreRequestsRefreshFailure? refreshFailure,
  }) => StoreRequestsLoaded(
    requests: requests ?? this.requests,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    refreshFailure: refreshFailure,
  );
}

final class StoreRequestsRefreshFailure {
  final String message;

  // Not const: each failure must be a distinct instance.
  StoreRequestsRefreshFailure(this.message);
}
