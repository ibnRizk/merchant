import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/error/exceptions.dart';
import 'package:ssm_merchant/core/error/failures.dart';
import 'package:ssm_merchant/features/order_chat/data/datasources/order_chat_remote_data_source.dart';
import 'package:ssm_merchant/features/order_chat/data/repos/order_chat_repository_impl.dart';
import 'package:ssm_merchant/features/order_chat/domain/entities/order_message.dart';
import 'package:ssm_merchant/features/order_chat/domain/order_chat_failures.dart';

import '../../../helpers/fake_dio_consumer.dart';
import '../../../helpers/test_localizations.dart';

const String _path = '/vendor/orders/100120/messages';

Map<String, dynamic> _json(int id, {Object? imageUrl}) => <String, dynamic>{
  'id': id,
  'order_id': 100120,
  'sender_type': 'customer',
  'is_mine': false,
  'body': 'Hello',
  'image_url': imageUrl,
  'read_at': null,
  'created_at': '2026-12-28T12:00:00+00:00',
};

Map<String, dynamic> _page(List<Map<String, dynamic>> messages) =>
    <String, dynamic>{
      'order_id': 100120,
      'can_send': true,
      'other_party': <String, dynamic>{'type': 'customer', 'name': 'Sara'},
      'messages': messages,
    };

void main() {
  late FakeDioConsumer client;
  late OrderChatRepositoryImpl repository;
  late Directory temp;

  setUpAll(registerTestLocalizations);

  setUp(() {
    client = FakeDioConsumer();
    repository = OrderChatRepositoryImpl(
      remote: OrderChatRemoteDataSourceImpl(client: client),
    );
    temp = Directory.systemTemp.createTempSync('order_chat_test');
  });

  tearDown(() => temp.deleteSync(recursive: true));

  Future<OrderChatPage> read() async =>
      (await repository.getMessages(100120)).getOrElse(() => throw 'failed');

  Failure failureOf(Either<Failure, Object> result) =>
      result.fold((Failure f) => f, (_) => throw 'succeeded');

  group('getMessages', () {
    test('reads the newest page from the order path', () async {
      client.response = _page(<Map<String, dynamic>>[]);

      await read();

      expect(client.calls.single.path, _path);
      expect(client.calls.single.query, <String, dynamic>{'limit': 50});
    });

    test('passes after_id', () async {
      client.response = _page(<Map<String, dynamic>>[]);

      await repository.getMessages(100120, afterId: 7);

      expect(client.calls.single.query, containsPair('after_id', 7));
    });

    test('passes before_id', () async {
      client.response = _page(<Map<String, dynamic>>[]);

      await repository.getMessages(100120, beforeId: 7);

      expect(client.calls.single.query, containsPair('before_id', 7));
    });

    test('reads can_send and the customer name', () async {
      client.response = _page(<Map<String, dynamic>>[]);

      final OrderChatPage page = await read();

      expect(page.canSend, isTrue);
      expect(page.customerName, 'Sara');
    });

    test('reads a message', () async {
      client.response = _page(<Map<String, dynamic>>[_json(3)]);

      final OrderMessage message = (await read()).messages.single;

      expect(message.id, 3);
      expect(message.isMine, isFalse);
      expect(message.body, 'Hello');
      expect(message.hasImage, isFalse);
      expect(message.createdAt!.toUtc(), DateTime.utc(2026, 12, 28, 12));
    });

    test('a null body is empty text', () async {
      client.response = _page(<Map<String, dynamic>>[
        _json(3, imageUrl: 'https://api.example.com/image')..['body'] = null,
      ]);

      final OrderMessage message = (await read()).messages.single;

      expect(message.body, '');
      expect(message.hasImage, isTrue);
    });

    test('a full page may have more', () async {
      client.response = _page(<Map<String, dynamic>>[
        for (int id = 1; id <= 50; id++) _json(id),
      ]);

      expect((await read()).hasMore, isTrue);
    });

    test('a short page is the last one', () async {
      client.response = _page(<Map<String, dynamic>>[_json(1)]);

      expect((await read()).hasMore, isFalse);
    });

    test('an unexpected response is a failure', () async {
      client.response = 'oops';

      final result = await repository.getMessages(100120);

      expect(failureOf(result), isA<ServerFailure>());
    });
  });

  group('sendMessage', () {
    setUp(
      () => client.response = <String, dynamic>{
        'message': _json(8)..['is_mine'] = true,
      },
    );

    test('posts trimmed text and returns the message', () async {
      final result = await repository.sendMessage(100120, body: ' Hi ');

      expect(result.getOrElse(() => throw 'failed').id, 8);
      expect(client.calls.single.verb, 'POST');
      expect(client.calls.single.path, _path);
      final fields = client.calls.single.formData!.fields;
      expect(fields.single.key, 'body');
      expect(fields.single.value, 'Hi');
    });

    test('a photo alone is sent without a body', () async {
      final File photo = File('${temp.path}/photo.jpg')
        ..writeAsBytesSync(<int>[1, 2, 3]);

      await repository.sendMessage(100120, imagePath: photo.path);

      final form = client.calls.single.formData!;
      expect(form.fields, isEmpty);
      expect(form.files.single.key, 'image');
    });

    test('a photo over 5 MB is refused without a request', () async {
      final File photo = File('${temp.path}/photo.jpg');
      photo.openSync(mode: FileMode.write)
        ..truncateSync(OrderChatRepositoryImpl.maxImageBytes + 1)
        ..closeSync();

      final result = await repository.sendMessage(
        100120,
        imagePath: photo.path,
      );

      expect(failureOf(result), isA<ChatImageTooLargeFailure>());
      expect(client.calls, isEmpty);
    });

    test('409 is a conflict', () async {
      client.error = const ConflictException(code: 'chat_closed');

      final result = await repository.sendMessage(100120, body: 'Hi');

      expect(failureOf(result), isA<ConflictFailure>());
    });

    test('429 is a rate limit', () async {
      client.error = const ServerException(statusCode: 429);

      final result = await repository.sendMessage(100120, body: 'Hi');

      expect(failureOf(result), isA<ChatRateLimitedFailure>());
    });
  });

  test('getImage reads the bytes from a path built from the ids', () async {
    client.response = <int>[1, 2, 3];

    final result = await repository.getImage(
      const OrderMessage(id: 8, orderId: 100120, isMine: false, hasImage: true),
    );

    expect(result.getOrElse(() => throw 'failed'), <int>[1, 2, 3]);
    expect(client.calls.single.path, '$_path/8/image');
  });
}
