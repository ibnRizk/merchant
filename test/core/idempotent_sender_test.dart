import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/api/idempotent_sender.dart';
import 'package:ssm_merchant/core/error/exceptions.dart';
import 'package:ssm_merchant/core/error/failures.dart';

void main() {
  late IdempotentSender sender;
  late List<String> keysSent;
  int issued = 0;

  setUp(() {
    issued = 0;
    keysSent = <String>[];
    sender = IdempotentSender(newKey: () => 'key-${++issued}');
  });

  Future<Either<Failure, int>> send(
    Object request, {
    Object resource = 1,
    Object? error,
  }) => sender.send<int>(
    request: request,
    resource: resource,
    send: (String key) async {
      keysSent.add(key);
      if (error != null) throw error;
      return 42;
    },
  );

  test('sends the key it issues and returns the result', () async {
    final Either<Failure, int> result = await send('quote');

    expect(keysSent, <String>['key-1']);
    expect(result, const Right<Failure, int>(42));
  });

  test('a retry after a network failure reuses the key', () async {
    await send(
      'quote',
      error: const InternetConnectionException(message: 'offline'),
    );
    await send('quote');

    expect(keysSent, <String>['key-1', 'key-1']);
  });

  test('a retry after a server answer gets a fresh key', () async {
    await send('quote', error: const ServerException(statusCode: 500));
    await send('quote');

    expect(keysSent, <String>['key-1', 'key-2']);
  });

  test('a different request gets its own key', () async {
    await send(
      'quote',
      error: const InternetConnectionException(message: 'offline'),
    );
    await send('reject');

    expect(keysSent, <String>['key-1', 'key-2']);
  });

  test('success drops the pending keys of the same resource only', () async {
    const InternetConnectionException offline = InternetConnectionException(
      message: 'offline',
    );
    await send('reject', error: offline);
    await send('other', resource: 2, error: offline);
    await send('quote');

    await send('reject');
    await send('other', resource: 2);

    // reject (key-1) is stale after the quote succeeded; other (key-2) kept.
    expect(keysSent, <String>['key-1', 'key-2', 'key-3', 'key-4', 'key-2']);
  });
}
