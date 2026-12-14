import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/features/store_requests/domain/entities/store_request.dart';
import 'package:ssm_merchant/features/store_requests/presentation/cubit/request/store_request_cubit.dart';

import '../store_requests_fakes.dart';

const StoreRequestImage _photo5 = StoreRequestImage(
  id: 5,
  url: 'https://api.ssm-sa.com/api/v1/vendor/store-requests/9/images/5',
);
const StoreRequestImage _photo6 = StoreRequestImage(id: 6);

void main() {
  late FakeStoreRequestsRepository repository;
  late StoreRequestCubit cubit;

  StoreRequestLoaded loaded() => cubit.state as StoreRequestLoaded;

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUp(() {
    repository = FakeStoreRequestsRepository();
    cubit = StoreRequestCubit(repository: repository);
  });

  tearDown(() => cubit.close());

  group('photos', () {
    test('every photo is loaded by its own id or url', () async {
      repository.requestResult = Right(
        aStoreRequest(9, images: const <StoreRequestImage>[_photo5, _photo6]),
      );

      await cubit.load(9);
      await settle();

      expect(repository.imageCalls, <String>[_photo5.key, _photo6.key]);
      expect(loaded().imageOf(_photo5)?.status, RequestImageStatus.loaded);
      expect(loaded().imageOf(_photo6)?.bytes, <int>[1, 2, 3]);
    });

    test('a failed photo keeps the request on screen and can retry', () async {
      repository
        ..requestResult = Right(
          aStoreRequest(9, images: const <StoreRequestImage>[_photo5]),
        )
        ..imageResults[_photo5.key] = const Left(
          ServerFailure(statusCode: 404),
        );

      await cubit.load(9);
      await settle();
      expect(loaded().request.id, 9);
      expect(loaded().imageOf(_photo5)?.status, RequestImageStatus.failed);

      repository.imageResults.remove(_photo5.key);
      await cubit.loadImage(_photo5);

      expect(loaded().imageOf(_photo5)?.status, RequestImageStatus.loaded);
    });

    test('a refresh keeps loaded photos and does not refetch them', () async {
      repository.requestResult = Right(
        aStoreRequest(9, images: const <StoreRequestImage>[_photo5]),
      );
      await cubit.load(9);
      await settle();

      await cubit.refresh();
      await settle();

      expect(repository.imageCalls, <String>[_photo5.key]);
      expect(loaded().imageOf(_photo5)?.status, RequestImageStatus.loaded);
    });
  });

  group('price', () {
    test('sending a price marks the request quoted', () async {
      await cubit.load(9);

      await cubit.sendQuote(aStoreQuote);

      expect(repository.quotes, <StoreRequestQuote>[aStoreQuote]);
      expect(loaded().request.status, StoreRequestStatus.quoted);
      expect(loaded().notice, isA<StoreQuoteSentNotice>());
      expect(loaded().isSending, isFalse);
    });

    test('an invalid price is announced and not sent', () async {
      await cubit.load(9);

      await cubit.sendQuote(
        const StoreRequestQuote(itemsAmount: 80, summary: 'x', validMinutes: 0),
      );

      expect(repository.quotes, isEmpty);
      expect(
        (loaded().notice as StoreQuoteInvalidNotice).error,
        StoreQuoteError.invalidValidity,
      );
    });

    test('422 not actionable is announced and the request reloaded', () async {
      await cubit.load(9);
      repository
        ..quoteResult = const Left(
          ConflictFailure(code: 'store_request_quote_not_actionable'),
        )
        ..requestResult = Right(
          aStoreRequest(9, status: StoreRequestStatus.cancelled),
        );

      await cubit.sendQuote(aStoreQuote);
      expect(loaded().notice, isA<StoreRequestNotActionableNotice>());
      await settle();

      expect(repository.requestCalls, 2);
      expect(loaded().request.status, StoreRequestStatus.cancelled);
      expect(loaded().isSending, isFalse);
    });

    test('another failure shows its message', () async {
      await cubit.load(9);
      repository.quoteResult = const Left(NetworkFailure(message: 'offline'));

      await cubit.sendQuote(aStoreQuote);

      expect((loaded().notice as StoreRequestFailureNotice).message, 'offline');
      expect(loaded().request.status, StoreRequestStatus.pending);
    });

    test('a request already priced is not priced again', () async {
      repository.requestResult = Right(
        aStoreRequest(9, status: StoreRequestStatus.quoted),
      );
      await cubit.load(9);

      await cubit.sendQuote(aStoreQuote);

      expect(repository.quotes, isEmpty);
    });
  });

  group('reject', () {
    test('sends the reason and marks the request rejected', () async {
      await cubit.load(9);

      await cubit.reject(reason: 'الأصناف غير متوفرة');

      expect(repository.rejects, <String>['الأصناف غير متوفرة']);
      expect(loaded().request.status, StoreRequestStatus.rejected);
      expect(loaded().notice, isA<StoreRequestRejectedNotice>());
    });

    test('a request the customer already answered is not rejected', () async {
      repository.requestResult = Right(
        aStoreRequest(9, status: StoreRequestStatus.converted),
      );
      await cubit.load(9);

      await cubit.reject(reason: 'x');

      expect(repository.rejects, isEmpty);
    });

    test('422 not actionable is announced and the request reloaded', () async {
      await cubit.load(9);
      repository
        ..rejectResult = const Left(ConflictFailure())
        ..requestResult = Right(
          aStoreRequest(9, status: StoreRequestStatus.cancelled),
        );

      await cubit.reject();
      expect(loaded().notice, isA<StoreRequestNotActionableNotice>());
      await settle();

      expect(loaded().request.status, StoreRequestStatus.cancelled);
    });
  });

  group('refresh', () {
    test('a failed refresh keeps what is on screen', () async {
      await cubit.load(9);
      repository.requestResult = const Left(NetworkFailure());

      await cubit.refresh();

      expect(loaded().request.id, 9);
    });

    test('a read that started before a command cannot undo it', () async {
      await cubit.load(9);
      final Completer<Either<Failure, StoreRequest>> slow = Completer();
      repository.pendingRequest = slow.future;

      final Future<void> read = cubit.refresh();
      repository.pendingRequest = null;
      await cubit.sendQuote(aStoreQuote);
      slow.complete(Right(aStoreRequest(9)));
      await read;

      expect(loaded().request.status, StoreRequestStatus.quoted);
    });
  });
}
