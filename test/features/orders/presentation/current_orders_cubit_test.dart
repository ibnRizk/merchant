import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/features/orders/domain/entities/merchant_order.dart';
import 'package:ssm_merchant/features/orders/domain/entities/order_status.dart';
import 'package:ssm_merchant/features/orders/domain/order_failures.dart';
import 'package:ssm_merchant/features/orders/domain/params/order_command.dart';
import 'package:ssm_merchant/features/orders/presentation/cubit/current_orders/current_orders_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../orders_fakes.dart';

void main() {
  unknownStatusTests();
  late FakeOrdersRepository repository;
  late CurrentOrdersCubit cubit;

  CurrentOrdersLoaded loaded() => cubit.state as CurrentOrdersLoaded;
  MerchantOrder orderById(int id) =>
      loaded().orders.firstWhere((MerchantOrder o) => o.id == id);

  setUp(() {
    repository = FakeOrdersRepository();
    cubit = CurrentOrdersCubit(repository: repository);
  });

  tearDown(() => cubit.close());

  group('load', () {
    test('splits new and active orders', () async {
      await cubit.load();

      expect(loaded().newOrders.map((MerchantOrder o) => o.id), <int>[1]);
      expect(loaded().activeOrders.map((MerchantOrder o) => o.id), <int>[2, 3]);
    });

    test('shows the failure message', () async {
      repository.onGetCurrent = () async =>
          const Left(NetworkFailure(message: 'offline'));

      await cubit.load();

      expect((cubit.state as CurrentOrdersLoadFailure).message, 'offline');
    });
  });

  group('accept', () {
    test('sends the last seen version', () async {
      await cubit.load();

      await cubit.accept(orderById(1));

      expect(repository.commands.single.action, OrderAction.accept);
      expect(repository.commands.single.expectedVersion, 1);
    });

    test('moves the order to active with the new version', () async {
      await cubit.load();

      await cubit.accept(orderById(1));

      expect(orderById(1).status, OrderStatus.accepted);
      expect(orderById(1).statusVersion, 2);
      expect(loaded().newOrders, isEmpty);
      expect(loaded().notice, isA<OrderUpdatedNotice>());
    });

    test('ignores a second tap while the first is in flight', () async {
      await cubit.load();
      final Completer<Either<Failure, OrderStatusChange>> pending = Completer();
      repository.onSendCommand = (_) => pending.future;

      final Future<void> first = cubit.accept(orderById(1));
      await cubit.accept(orderById(1));
      pending.complete(const Left(ServerFailure(message: 'refused')));
      await first;

      expect(repository.commands, hasLength(1));
    });
  });

  group('failures', () {
    // Audit 1.1: the customer cancelled while the merchant was accepting.
    test(
      "a refused accept carries the server's message and reloads the list",
      () async {
        await cubit.load();
        repository.onSendCommand = (_) async => const Left(
          TransitionRejectedFailure(message: ' الطلب لم يعد متاحاً '),
        );
        final Future<CurrentOrdersState> announced = cubit.stream.firstWhere(
          (CurrentOrdersState s) =>
              s is CurrentOrdersLoaded &&
              s.notice is OrderNoLongerAcceptableNotice,
        );

        await cubit.accept(orderById(1));
        final CurrentOrdersLoaded state =
            await announced as CurrentOrdersLoaded;
        await Future<void>.delayed(Duration.zero);

        expect(
          (state.notice as OrderNoLongerAcceptableNotice).serverMessage,
          'الطلب لم يعد متاحاً',
        );
        expect(repository.currentRequests, 2);
      },
    );

    test('a refused transition on another command stays a conflict', () async {
      await cubit.load();
      repository.onSendCommand = (_) async =>
          const Left(TransitionRejectedFailure());
      final Future<CurrentOrdersState> conflict = cubit.stream.firstWhere(
        (CurrentOrdersState s) =>
            s is CurrentOrdersLoaded && s.notice is OrderConflictNotice,
      );

      await cubit.advance(orderById(2));

      await conflict;
    });

    test('a 404 on accept stays a conflict', () async {
      await cubit.load();
      repository.onSendCommand = (_) async =>
          const Left(TransitionRejectedFailure(notFound: true));
      final Future<CurrentOrdersState> conflict = cubit.stream.firstWhere(
        (CurrentOrdersState s) =>
            s is CurrentOrdersLoaded && s.notice is OrderConflictNotice,
      );

      await cubit.accept(orderById(1));

      await conflict;
    });

    test('a conflict announces it and reloads the list', () async {
      await cubit.load();
      repository.onSendCommand = (_) async =>
          const Left(ConflictFailure(message: 'order-conflict'));
      final Future<CurrentOrdersState> conflict = cubit.stream.firstWhere(
        (CurrentOrdersState s) =>
            s is CurrentOrdersLoaded && s.notice is OrderConflictNotice,
      );

      await cubit.accept(orderById(1));
      await conflict;
      await Future<void>.delayed(Duration.zero);

      expect(repository.currentRequests, 2);
      expect(loaded().busyIds, isEmpty);
    });

    test('another failure shows its message and keeps the order', () async {
      await cubit.load();
      repository.onSendCommand = (_) async =>
          const Left(ServerFailure(message: 'order-transition-invalid'));

      await cubit.accept(orderById(1));

      expect(
        (loaded().notice as OrderActionFailedNotice).message,
        'order-transition-invalid',
      );
      expect(orderById(1).status, OrderStatus.pendingMerchant);
    });
  });

  group('advance', () {
    test('starts preparing an accepted order', () async {
      await cubit.load();

      await cubit.advance(orderById(2));

      expect(repository.commands.single.action, OrderAction.startPreparing);
      expect(orderById(2).status, OrderStatus.preparing);
    });

    test('marks a preparing order ready for pickup', () async {
      await cubit.load();

      await cubit.advance(orderById(3));

      expect(repository.commands.single.action, OrderAction.readyForPickup);
    });

    test('does nothing for a new order', () async {
      await cubit.load();

      await cubit.advance(orderById(1));

      expect(repository.commands, isEmpty);
    });
  });

  group('poll', () {
    test('replaces the list', () async {
      await cubit.load();
      repository.onGetCurrent = () async => Right(<MerchantOrder>[anOrder(7)]);

      await cubit.poll();

      expect(loaded().orders.map((MerchantOrder o) => o.id), <int>[7]);
    });

    test('a failure keeps the list without a notice', () async {
      await cubit.load();
      final CurrentOrdersState before = cubit.state;
      repository.onGetCurrent = () async =>
          const Left(NetworkFailure(message: 'offline'));

      await cubit.poll();

      expect(cubit.state, same(before));
    });

    test('a success recovers from a failed first load', () async {
      repository.onGetCurrent = () async =>
          const Left(NetworkFailure(message: 'offline'));
      await cubit.load();
      repository.onGetCurrent = () async => Right(<MerchantOrder>[anOrder(1)]);

      await cubit.poll();

      expect(loaded().orders.map((MerchantOrder o) => o.id), <int>[1]);
    });

    test('a list fetched before a command lands does not undo it', () async {
      await cubit.load();
      final Completer<Either<Failure, List<MerchantOrder>>> stale = Completer();
      repository.onGetCurrent = () => stale.future;
      final Future<void> poll = cubit.poll();

      await cubit.accept(orderById(1));
      stale.complete(Right(<MerchantOrder>[anOrder(1)]));
      await poll;

      expect(orderById(1).status, OrderStatus.accepted);
    });
  });

  test('reject sends the reason and removes the order', () async {
    await cubit.load();

    await cubit.reject(orderById(1), reason: RejectReason.itemUnavailable);

    expect(repository.commands.single.reason, 'item_unavailable');
    expect(loaded().newOrders, isEmpty);
    expect(loaded().activeOrders.map((MerchantOrder o) => o.id), <int>[2, 3]);
  });

  group('cancel', () {
    test('sends the reason, note and version of an accepted order', () async {
      await cubit.load();

      await cubit.cancel(
        orderById(2),
        reason: CancelReason.itemUnavailable,
        note: 'no buns',
      );

      expect(
        repository.commands.single,
        OrderCommand.cancel(
          orderId: 2,
          reason: CancelReason.itemUnavailable,
          note: 'no buns',
          expectedVersion: 1,
        ),
      );
    });

    test('removes a cancelled preparing order from the active list', () async {
      await cubit.load();

      await cubit.cancel(orderById(3), reason: CancelReason.storeClosing);

      expect(orderById(3).status, OrderStatus.cancelled);
      expect(loaded().activeOrders.map((MerchantOrder o) => o.id), <int>[2]);
    });

    test('is not sent for a new order', () async {
      await cubit.load();

      await cubit.cancel(orderById(1), reason: CancelReason.other);

      expect(repository.commands, isEmpty);
    });
  });
}

void unknownStatusTests() {
  test('an order with an unfamiliar status stays on the active list', () {
    final CurrentOrdersLoaded state = CurrentOrdersLoaded(
      orders: const <MerchantOrder>[
        MerchantOrder(id: 1, status: OrderStatus.unknown, amount: 10),
        MerchantOrder(id: 2, status: OrderStatus.pendingMerchant, amount: 10),
      ],
    );

    expect(state.newOrders.map((MerchantOrder o) => o.id), <int>[2]);
    expect(state.activeOrders.map((MerchantOrder o) => o.id), <int>[1]);
  });
}
