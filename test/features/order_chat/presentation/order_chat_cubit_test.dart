import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/features/order_chat/domain/entities/order_message.dart';
import 'package:ssm_merchant/features/order_chat/domain/order_chat_failures.dart';
import 'package:ssm_merchant/features/order_chat/presentation/cubit/order_chat/order_chat_cubit.dart';

import '../order_chat_fakes.dart';

const Left<Failure, OrderChatPage> _offline = Left<Failure, OrderChatPage>(
  NetworkFailure(message: 'offline'),
);

void main() {
  late FakeOrderChatRepository repository;
  late OrderChatCubit cubit;

  setUp(() {
    repository = FakeOrderChatRepository();
    cubit = OrderChatCubit(repository: repository);
  });

  tearDown(() => cubit.close());

  OrderChatLoaded loaded() => cubit.state as OrderChatLoaded;
  List<int> ids() => <int>[
    for (final OrderMessage m in loaded().messages) m.id,
  ];
  void answer(OrderChatPage page) =>
      repository.onRead = (_) async => Right<Failure, OrderChatPage>(page);

  group('load', () {
    test('shows the messages, oldest first', () async {
      answer(chatPage(<int>[2, 1]));

      await cubit.load(100120);

      expect(ids(), <int>[1, 2]);
      expect(loaded().customerName, 'Sara');
    });

    test('a failure can be retried', () async {
      repository.onRead = (_) async => _offline;
      await cubit.load(100120);
      expect(cubit.state, isA<OrderChatLoadFailure>());

      answer(chatPage(<int>[1]));
      await cubit.retry();

      expect(ids(), <int>[1]);
    });
  });

  group('sync', () {
    test('asks only for what came after the last read', () async {
      await cubit.load(100120);
      answer(chatPage(<int>[3]));

      await cubit.sync();

      expect(repository.reads.last.afterId, 2);
      expect(ids(), <int>[1, 2, 3]);
    });

    test('keeps reading while pages are full', () async {
      await cubit.load(100120);
      repository.onRead = (ChatRead read) async => Right(
        read.afterId == 2
            ? chatPage(<int>[3, 4], hasMore: true)
            : chatPage(<int>[5]),
      );

      await cubit.sync();

      expect(ids(), <int>[1, 2, 3, 4, 5]);
    });

    test('locks sending once the order has ended', () async {
      await cubit.load(100120);
      answer(chatPage(<int>[], canSend: false));

      await cubit.sync();

      expect(loaded().canSend, isFalse);
    });

    test('a failure keeps the messages', () async {
      await cubit.load(100120);
      repository.onRead = (_) async => _offline;

      await cubit.sync();

      expect(ids(), <int>[1, 2]);
    });

    test('a message sent meanwhile does not hide an earlier one', () async {
      await cubit.load(100120);
      await cubit.send(body: 'Hi'); // Becomes #9.
      answer(chatPage(<int>[8, 9]));

      await cubit.sync();

      expect(repository.reads.last.afterId, 2);
      expect(ids(), <int>[1, 2, 8, 9]);
    });

    test('a call during a sync runs once more after it', () async {
      await cubit.load(100120);
      final Completer<Either<Failure, OrderChatPage>> first =
          Completer<Either<Failure, OrderChatPage>>();
      repository.onRead = (_) => first.future;
      final Future<void> syncing = cubit.sync();
      unawaited(cubit.sync());
      answer(chatPage(<int>[3]));
      first.complete(Right(chatPage(<int>[])));

      await syncing;

      expect(ids(), <int>[1, 2, 3]);
    });
  });

  group('loadOlder', () {
    setUp(() async {
      answer(chatPage(<int>[5, 6], hasMore: true));
      await cubit.load(100120);
    });

    test('prepends the page before the oldest message', () async {
      answer(chatPage(<int>[3, 4]));

      await cubit.loadOlder();

      expect(repository.reads.last.beforeId, 5);
      expect(ids(), <int>[3, 4, 5, 6]);
      expect(loaded().hasOlder, isFalse);
    });

    test('after a failure waits for an explicit retry', () async {
      repository.onRead = (_) async => _offline;
      await cubit.loadOlder();
      final int reads = repository.reads.length;

      await cubit.loadOlder();
      expect(repository.reads, hasLength(reads));

      await cubit.loadOlder(retry: true);
      expect(repository.reads, hasLength(reads + 1));
    });
  });

  group('send', () {
    setUp(() => cubit.load(100120));

    void fail(Failure failure) =>
        repository.sendResult = Left<Failure, OrderMessage>(failure);

    test('adds the message and reports it', () async {
      await cubit.send(body: 'Hi');

      expect(ids(), <int>[1, 2, 9]);
      expect(loaded().notice, isA<ChatMessageSentNotice>());
      expect(loaded().isSending, isFalse);
    });

    test('blank text without a photo is not sent', () async {
      await cubit.send(body: '  ');

      expect(repository.sent, isEmpty);
    });

    test('a photo can be sent alone', () async {
      await cubit.send(imagePath: 'photo.jpg');

      expect(repository.sent.single, (body: '', imagePath: 'photo.jpg'));
    });

    test('a closed chat locks the composer', () async {
      fail(const ConflictFailure());

      await cubit.send(body: 'Hi');

      expect(loaded().canSend, isFalse);
      expect(loaded().notice, isA<ChatClosedNotice>());
    });

    test('a rate limit keeps the composer open', () async {
      fail(const ChatRateLimitedFailure());

      await cubit.send(body: 'Hi');

      expect(loaded().canSend, isTrue);
      expect(loaded().notice, isA<ChatRateLimitedNotice>());
    });

    test('an oversized photo is reported', () async {
      fail(const ChatImageTooLargeFailure());

      await cubit.send(imagePath: 'photo.jpg');

      expect(loaded().notice, isA<ChatImageTooLargeNotice>());
    });

    test('a lost connection checks whether the message landed', () async {
      fail(const NetworkFailure(message: 'offline'));
      final int reads = repository.reads.length;

      await cubit.send(body: 'Hi');

      expect(loaded().notice, isA<ChatSendFailedNotice>());
      expect(repository.reads, hasLength(reads + 1));
    });
  });

  test('a photo that fails to load is null', () async {
    expect(await cubit.loadImage(message(1, hasImage: true)), isNull);
  });
}
