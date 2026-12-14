import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/features/store_requests/domain/entities/store_request.dart';
import 'package:ssm_merchant/features/store_requests/presentation/cubit/requests/store_requests_cubit.dart';

import '../store_requests_fakes.dart';

void main() {
  late FakeStoreRequestsRepository repository;
  late StoreRequestsCubit cubit;

  StoreRequestsLoaded loaded() => cubit.state as StoreRequestsLoaded;
  List<int> ids(List<StoreRequest> requests) => <int>[
    for (final StoreRequest r in requests) r.id,
  ];

  setUp(() {
    repository = FakeStoreRequestsRepository();
    cubit = StoreRequestsCubit(repository: repository);
  });

  tearDown(() => cubit.close());

  test('load splits what needs pricing from the rest', () async {
    await cubit.load();

    expect(repository.pageCalls, <int>[1]);
    expect(ids(loaded().awaitingPrice), <int>[9, 7]);
    expect(ids(loaded().others), <int>[6]);
    expect(loaded().awaitingPriceCount, 2);
  });

  test('a failed load shows its message', () async {
    repository.pages[1] = const Left(NetworkFailure(message: 'offline'));

    await cubit.load();

    expect((cubit.state as StoreRequestsLoadFailure).message, 'offline');
  });

  test('a failed refresh keeps the list and reports it', () async {
    await cubit.load();
    repository.pages[1] = const Left(NetworkFailure(message: 'offline'));

    await cubit.refresh();

    expect(ids(loaded().requests), <int>[9, 7, 6]);
    expect(loaded().refreshFailure?.message, 'offline');
  });

  test('refresh after a failed load retries the load', () async {
    repository.pages[1] = const Left(NetworkFailure(message: 'offline'));
    await cubit.load();
    repository.pages[1] = Right(aPage(<StoreRequest>[aStoreRequest(9)]));

    await cubit.refresh();

    expect(ids(loaded().requests), <int>[9]);
  });

  group('load more', () {
    setUp(() {
      repository.pages[1] = Right(
        aPage(<StoreRequest>[
          aStoreRequest(9),
          aStoreRequest(8),
        ], totalSize: 20),
      );
    });

    test('appends the next page without repeating a request', () async {
      // Request 8 shifted onto page 2 as a new one arrived.
      repository.pages[2] = Right(
        aPage(
          <StoreRequest>[aStoreRequest(8), aStoreRequest(6)],
          page: 2,
          totalSize: 20,
        ),
      );
      await cubit.load();

      await cubit.loadMore();

      expect(repository.pageCalls, <int>[1, 2]);
      expect(ids(loaded().requests), <int>[9, 8, 6]);
      expect(loaded().page, 2);
    });

    test('a failed page keeps the list and offers a retry', () async {
      repository.pages[2] = const Left(NetworkFailure());
      await cubit.load();

      await cubit.loadMore();

      expect(ids(loaded().requests), <int>[9, 8]);
      expect(loaded().loadMoreFailed, isTrue);
      expect(loaded().isLoadingMore, isFalse);
    });

    test('nothing is fetched when no page remains', () async {
      repository.pages[1] = Right(aPage(<StoreRequest>[aStoreRequest(9)]));
      await cubit.load();

      await cubit.loadMore();

      expect(repository.pageCalls, <int>[1]);
    });
  });
}
