import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/invite_screen.dart';
import 'package:karida_mesh/app/join_confirm_screen.dart';
import 'package:karida_mesh/app/my_device.dart';
import 'package:karida_mesh/app/qr_view.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/proto/meshtastic/channel.pb.dart';
import 'package:karida_mesh/radio/device_settings.dart';
import 'package:karida_mesh/radio/simulated_link.dart';
import 'package:karida_mesh/team/team_link.dart';
import 'package:material_ui/material_ui.dart';

import 'simple_areas.dart';
import 'simple_map.dart';

/// An invitation tapped outside of the app.
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const device = MyDevice(SimulatedLink.id, 'Simulated');
  const channel = MethodChannel('mesh/phone');
  const key = 'SECRETKEY-FOR-LINK-TESTS-1234567';
  late Directory folder;
  late SimulatedLink link;
  late AppController c;

  /// What waits on the phone.
  String? waiting;

  final tapped =
      '${TeamLink([ChannelSettings(name: 'Hike', psk: key.codeUnits)]).toUri()}';

  setUp(() {
    folder = Directory.systemTemp.createTempSync();
    waiting = null;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'info') return <String, Object?>{};
      if (call.method != 'takeLink') return null;
      final text = waiting;
      waiting = null;
      return text;
    });
    c = AppController(
      folder,
      makeLink: (_) =>
          link = SimulatedLink(delay: const Duration(milliseconds: 1)),
    );
  });
  tearDown(() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
    folder.deleteSync(recursive: true);
  });

  Future<void> until(bool Function() ok) async {
    for (var i = 0; i < 1500 && !ok(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(ok(), isTrue, reason: 'too slow');
  }

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 10; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(t.takeException(), isNull);
  }

  Future<void> show(WidgetTester t, {bool opening = false}) async {
    await t.pumpWidget(
      KaridaMesh(
        c,
        locale: const Locale('en'),
        opening: opening,
        map: SimpleMap.new,
        areas: SimpleAreas(),
      ),
    );
    await settle(t);
  }

  Future<void> tap(WidgetTester t, String text) async {
    waiting = text;
    await binding.defaultBinaryMessenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(const MethodCall('linkArrived')),
      (_) {},
    );
    await settle(t);
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    c.dispose();
  }

  testWidgets('starts the app without any device, then waits for one', (
    t,
  ) async {
    await t.runAsync(() async {
      waiting = tapped;
      await c.begin();
      expect(waiting, isNull);
      await show(t, opening: true); // The moving logo does not hold it up.
      expect(find.text('Invitation to "Hike"'), findsOneWidget);
      expect(find.text('Connect your device first.'), findsOneWidget);
      expect(find.text('Find a device'), findsOneWidget);
      expect(find.text('Join'), findsNothing);
      expect(c.openLink.value, isNull); // The key does not stay around.

      await c.connect(device);
      await until(() => c.isReady);
      final before = c.data!.settings;
      await settle(t);
      expect(find.text('Join "Hike"?'), findsOneWidget);
      expect(c.data!.settings.sameAs(before), isTrue);
      expect(c.changing, isFalse);
      await close(t);
    });
  });

  testWidgets('while the app is open: only a yes changes the device', (
    t,
  ) async {
    await t.runAsync(() async {
      await c.begin();
      await c.connect(device);
      await until(() => c.isReady);
      final before = c.data!.settings;
      await show(t);
      await tap(t, tapped);
      expect(find.text('Join "Hike"?'), findsOneWidget);
      await settle(t);
      expect(c.data!.settings.sameAs(before), isTrue);

      // A second tap does not pile up pages.
      await tap(t, tapped);
      expect(
        find.byType(JoinConfirmScreen, skipOffstage: false),
        findsOneWidget,
      );
      await t.scrollUntilVisible(
        find.text('Join'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await t.tap(find.text('Join'));
      await until(() => c.changing);
      await until(() => !c.changing);
      expect(c.data!.main!.name, 'Hike');
      await close(t);
      for (final f in folder.listSync().whereType<File>()) {
        final all = String.fromCharCodes(f.readAsBytesSync());
        expect(all, isNot(contains('SECRETKEY')), reason: f.path);
        expect(all, isNot(contains(tapped.split('#').last)), reason: f.path);
      }
    });
  });

  testWidgets('out of reach: the page asks as soon as the device is back', (
    t,
  ) async {
    await t.runAsync(() async {
      await c.begin();
      await c.connect(device);
      await until(() => c.isReady);
      link.leave();
      await until(() => !c.isReady);
      await show(t);
      await tap(t, tapped);
      expect(find.text('Connect your device first.'), findsOneWidget);
      link.comeBack();
      await until(() => c.isReady);
      await settle(t);
      expect(find.text('Join "Hike"?'), findsOneWidget);
      await close(t);
    });
  });

  testWidgets('waits while the device is being changed', (t) async {
    await t.runAsync(() async {
      await c.begin();
      await c.connect(device);
      await until(() => c.isReady);
      await show(t);
      c.changing = true;
      await tap(t, tapped);
      expect(find.byType(JoinConfirmScreen), findsNothing);
      c
        ..changing = false
        ..markSeen('x'); // Tells the screens.
      await settle(t);
      expect(find.text('Join "Hike"?'), findsOneWidget);
      await close(t);
    });
  });

  testWidgets('says why it refuses a link', (t) async {
    await t.runAsync(() async {
      await c.begin();
      await show(t);
      for (final (text, says) in [
        ('https://karida.jp/join/', 'This is not an invitation to a team.'),
        ('https://karida.jp/join/#', 'This invitation is damaged.'),
        ('${TeamLink.karida}#${'A' * 4999}', 'This invitation is damaged.'),
        ('https://karida.jp/join/?x=%zz#%%', 'This invitation is damaged.'),
      ]) {
        await tap(t, text);
        expect(find.textContaining(says), findsOneWidget, reason: text);
        expect(find.byType(JoinConfirmScreen), findsNothing);
        await t.tap(find.text('OK'));
        await settle(t);
      }
      await close(t);
    });
  });

  testWidgets('the switch for the official app changes only the address', (
    t,
  ) async {
    await t.runAsync(() async {
      await c.begin();
      await c.connect(device);
      await until(() => c.isReady);
      await t.pumpWidget(const SizedBox());
      await show(t);
      t
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(MaterialPageRoute<void>(builder: (_) => InviteScreen(c)));
      await settle(t);
      String code() =>
          t.widget<QrView>(find.byType(QrView, skipOffstage: false)).data;
      final ours = code();
      expect(ours, startsWith('https://karida.jp/join/?add=true#'));
      await t.scrollUntilVisible(
        find.text('For the official Meshtastic app'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await t.tap(find.text('For the official Meshtastic app'));
      await settle(t);
      await t.scrollUntilVisible(
        find.byType(QrView),
        -100,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        code(),
        ours.replaceFirst(
          'https://karida.jp/join/',
          'https://meshtastic.org/e/',
        ),
      );
      await close(t);
    });
  });

  test('phones know the address', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final ours = Uri.parse(TeamLink.karida);
    expect(manifest, contains('android:autoVerify="true"'));
    expect(manifest, contains('<data android:host="${ours.host}"/>'));
    expect(manifest, contains('<data android:path="${ours.path}"/>'));
    expect(
      File('ios/Runner/Runner.entitlements').readAsStringSync(),
      contains('applinks:${ours.host}'),
    );
    // Otherwise Flutter opens the address as a page of the app, and logs it.
    expect(
      manifest,
      matches(RegExp(r'"flutter_deeplinking_enabled"\s+android:value="false"')),
    );
    expect(
      File('ios/Runner/Info.plist').readAsStringSync(),
      matches(RegExp(r'<key>FlutterDeepLinkingEnabled</key>\s+<false/>')),
    );
  });

  test('both addresses, also without the slash', () {
    final data = tapped.split('#').last;
    for (final a in [
      'https://karida.jp/join/?add=true#',
      'https://karida.jp/join?add=true#',
      'https://www.karida.jp/join/?add=true#',
      'https://meshtastic.org/e/?add=true#',
    ]) {
      final l = TeamLink.parse('$a$data');
      expect((l.channels.single.name, l.replace), ('Hike', false), reason: a);
      expect(DeviceSettings.isPublic(l.channels.single), isFalse);
    }
    for (final a in [
      'https://karida.jp.example.com/join/#',
      'https://karida.jp/joint/#',
      'https://example.com/join/#',
    ]) {
      expect(
        () => TeamLink.parse('$a$data'),
        throwsA(isA<LinkRefused>()),
        reason: a,
      );
    }
  });
}
