import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/entities/store_availability.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/features/home/domain/repos/store_status_repository.dart';
import 'package:ssm_merchant/features/home/presentation/cubit/store_status/store_status_cubit.dart';

const StoreAvailability onSchedule = StoreAvailability(
  mode: AvailabilityMode.schedule,
  isAcceptingOrders: false,
  hasWorkingHours: true,
  withinWorkingHours: false,
  timezone: 'Asia/Riyadh',
);

StoreAvailability applied(AvailabilityMode mode) => onSchedule.expecting(mode);

class FakeStoreStatusRepository implements StoreStatusRepository {
  Future<Either<Failure, StoreAvailability>> Function() onGet = () async =>
      const Right(onSchedule);
  Future<Either<Failure, StoreAvailability>> Function(AvailabilityMode mode)
  onSet = (AvailabilityMode mode) async => Right(applied(mode));
  final List<AvailabilityMode> requests = <AvailabilityMode>[];
  int getCalls = 0;

  @override
  Future<Either<Failure, StoreAvailability>> getAvailability() {
    getCalls++;
    return onGet();
  }

  @override
  Future<Either<Failure, StoreAvailability>> setMode(AvailabilityMode mode) {
    requests.add(mode);
    return onSet(mode);
  }
}

void main() {
  late FakeStoreStatusRepository repository;
  late StoreStatusCubit cubit;

  setUp(() {
    repository = FakeStoreStatusRepository();
    cubit = StoreStatusCubit(repository: repository);
  });

  tearDown(() => cubit.close());

  group('load', () {
    test('shows the server availability', () async {
      await cubit.load();

      expect(cubit.state.availability, onSchedule);
      expect(cubit.state.loadFailed, isFalse);
    });

    test('a failed first load offers a retry', () async {
      repository.onGet = () async =>
          const Left(NetworkFailure(message: 'offline'));

      await cubit.load();

      expect(cubit.state.availability, isNull);
      expect(cubit.state.loadFailed, isTrue);
    });

    test('a failed refresh keeps what is on screen', () async {
      await cubit.load();
      repository.onGet = () async =>
          const Left(NetworkFailure(message: 'offline'));

      await cubit.load();

      expect(cubit.state.availability, onSchedule);
      expect(cubit.state.failure, isNull);
    });

    test('is skipped while a change is in flight', () async {
      await cubit.load();
      final Completer<Either<Failure, StoreAvailability>> pending = Completer();
      repository.onSet = (_) => pending.future;

      final Future<void> change = cubit.setMode(AvailabilityMode.open);
      await cubit.load();
      pending.complete(Right(applied(AvailabilityMode.open)));
      await change;

      expect(repository.getCalls, 1);
    });

    test('a poll that started before a change cannot undo it', () async {
      await cubit.load();
      final Completer<Either<Failure, StoreAvailability>> slowGet = Completer();
      repository.onGet = () => slowGet.future;

      final Future<void> poll = cubit.load();
      await cubit.setMode(AvailabilityMode.open);
      slowGet.complete(const Right(onSchedule));
      await poll;

      expect(cubit.state.availability?.mode, AvailabilityMode.open);
    });
  });

  group('setMode', () {
    test('is ignored before the availability is known', () async {
      await cubit.setMode(AvailabilityMode.open);

      expect(repository.requests, isEmpty);
    });

    test(
      'shows the new mode right away while the request is in flight',
      () async {
        await cubit.load();
        final Completer<Either<Failure, StoreAvailability>> pending =
            Completer();
        repository.onSet = (_) => pending.future;

        final Future<void> change = cubit.setMode(AvailabilityMode.open);

        expect(cubit.state.availability?.mode, AvailabilityMode.open);
        expect(cubit.state.availability?.isAcceptingOrders, isTrue);
        expect(cubit.state.isUpdating, isTrue);
        pending.complete(Right(applied(AvailabilityMode.open)));
        await change;
        expect(cubit.state.isUpdating, isFalse);
      },
    );

    test('sends the picked mode', () async {
      await cubit.load();

      await cubit.setMode(AvailabilityMode.closed);

      expect(repository.requests, <AvailabilityMode>[AvailabilityMode.closed]);
    });

    test("keeps the server's answer over the expected one", () async {
      await cubit.load();
      const StoreAvailability serverSays = StoreAvailability(
        mode: AvailabilityMode.open,
        isAcceptingOrders: false,
      );
      repository.onSet = (_) async => const Right(serverSays);

      await cubit.setMode(AvailabilityMode.open);

      expect(cubit.state.availability, serverSays);
    });

    test('reverts and reports the message when the request fails', () async {
      await cubit.load();
      repository.onSet = (_) async =>
          const Left(NetworkFailure(message: 'offline'));

      await cubit.setMode(AvailabilityMode.open);

      expect(cubit.state.availability, onSchedule);
      expect(cubit.state.failure?.message, 'offline');
    });

    test('ignores the current mode', () async {
      await cubit.load();

      await cubit.setMode(AvailabilityMode.schedule);

      expect(repository.requests, isEmpty);
    });

    test('never sends an unknown mode', () async {
      await cubit.load();

      await cubit.setMode(AvailabilityMode.unknown);

      expect(repository.requests, isEmpty);
    });

    test('ignores a second change while one is in flight', () async {
      await cubit.load();
      final Completer<Either<Failure, StoreAvailability>> pending = Completer();
      repository.onSet = (_) => pending.future;

      final Future<void> first = cubit.setMode(AvailabilityMode.open);
      await cubit.setMode(AvailabilityMode.closed);
      pending.complete(Right(applied(AvailabilityMode.open)));
      await first;

      expect(repository.requests, <AvailabilityMode>[AvailabilityMode.open]);
    });
  });
}
