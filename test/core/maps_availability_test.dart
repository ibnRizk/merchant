import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/services/maps/maps_availability.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel(MapsAvailability.channelName);
  final TestDefaultBinaryMessenger messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late int calls;

  void answer(Object? Function(MethodCall call) handler) {
    messenger.setMockMethodCallHandler(channel, (MethodCall call) async {
      calls++;
      return handler(call);
    });
  }

  setUp(() => calls = 0);
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('is always available off iOS, without asking native', () async {
    answer((_) => false);

    expect(await MapsAvailability(isIOS: false).isConfigured(), isTrue);
    expect(calls, 0);
  });

  test('is available on iOS when native has an API key', () async {
    answer((MethodCall call) => call.method == 'isConfigured');

    expect(await MapsAvailability(isIOS: true).isConfigured(), isTrue);
  });

  test('is unavailable on iOS when native has no API key', () async {
    answer((_) => false);

    expect(await MapsAvailability(isIOS: true).isConfigured(), isFalse);
  });

  test('is unavailable on iOS when native returns null', () async {
    answer((_) => null);

    expect(await MapsAvailability(isIOS: true).isConfigured(), isFalse);
  });

  test('is unavailable on iOS when the channel is not registered', () async {
    expect(await MapsAvailability(isIOS: true).isConfigured(), isFalse);
  });

  test('is unavailable on iOS when native reports an error', () async {
    answer((_) => throw PlatformException(code: 'error'));

    expect(await MapsAvailability(isIOS: true).isConfigured(), isFalse);
  });

  test('asks native only once per instance', () async {
    answer((_) => true);
    final MapsAvailability availability = MapsAvailability(isIOS: true);

    await availability.isConfigured();
    await availability.isConfigured();

    expect(calls, 1);
  });
}
