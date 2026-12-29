import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/account/session_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const store = PhoneSessionStore();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

  /// Like the package on Android after the phone lost the key: nothing works
  /// until it may throw everything away, and that call writes nothing.
  late String? kept;
  late bool keyLost;
  setUp(() {
    kept = 'old';
    keyLost = true;
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = call.arguments as Map;
      if (keyLost) {
        if ((args['options'] as Map)['resetOnError'] != 'true') {
          throw PlatformException(code: 'Exception encountered');
        }
        keyLost = false;
        kept = null;
        return null;
      }
      switch (call.method) {
        case 'write':
          kept = args['value'] as String;
        case 'read':
          return kept;
        case 'delete':
          kept = null;
      }
      return null;
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  // These tests run as Android.
  test('a renewed login never throws the old one away', () async {
    await expectLater(store.write('new'), throwsA(isA<PlatformException>()));
    expect(kept, 'old');
  });

  test('signing in works again after the phone lost its key', () async {
    await store.write('new', fresh: true);
    expect(await store.read(), 'new');
  });
}
