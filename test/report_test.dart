import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/about_screen.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/report/error_report.dart';
import 'package:karida_mesh/report/error_reports.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'simple_areas.dart';
import 'simple_map.dart';

const phone = {
  'model': 'Pixel 10a',
  'system': 'Android 17',
  'version': '0.2.0 (5)',
  'battery': 80,
};

final stack = StackTrace.fromString('''
#0      Team.join (package:karida_mesh/team/join_plan.dart:12:3)
#1      main.<anonymous closure> (file:///Users/hana/secret/test.dart:9:1)
#2      Timer._run (dart:async/timer.dart:20:5)
''');

void main() {
  late Directory folder;
  late List<String> sent;
  late DateTime now;
  Object? trouble;
  var answer = 200;
  setUp(() {
    folder = Directory.systemTemp.createTempSync();
    sent = [];
    trouble = null;
    answer = 200;
    now = DateTime(2026, 12, 29, 12);
  });
  tearDown(() => folder.deleteSync(recursive: true));

  ErrorReports start() => ErrorReports(
    folder,
    clock: () => now,
    phone: () async => phone,
    post: (r) async {
      if (trouble case final e?) throw e;
      sent.add(r);
      return answer;
    },
  );
  List<FileSystemEntity> kept() {
    final d = Directory('${folder.path}/reports');
    return d.existsSync() ? d.listSync() : [];
  }

  test('a report holds this and nothing else', () {
    final r = errorReport(
      const FormatException('Hana is at 35.4561, 139.1647'),
      stack,
      time: DateTime.utc(2026, 12, 29, 3),
      released: true,
      phone: phone,
    );
    expect(r.remove('event_id'), matches(RegExp(r'^[0-9a-f]{32}$')));
    expect(jsonDecode(jsonEncode(r)), {
      'timestamp': '2026-12-29T03:00:00.000Z',
      'platform': 'dart',
      'level': 'error',
      'environment': 'production',
      'release': 'jp.karida.mesh@0.2.0+5',
      'contexts': {
        'device': {'model': 'Pixel 10a'},
        'os': {'name': 'Android', 'version': '17'},
      },
      'exception': {
        'values': [
          {
            'type': 'FormatException',
            'mechanism': {'type': 'dart', 'handled': false},
            'stacktrace': {
              'frames': [
                {
                  'function': 'Timer._run',
                  'abs_path': 'dart:async/timer.dart',
                  'filename': 'timer.dart',
                  'lineno': 20,
                  'colno': 5,
                  'in_app': false,
                },
                {'function': 'main.<fn>', 'in_app': false},
                {
                  'function': 'Team.join',
                  'abs_path': 'package:karida_mesh/team/join_plan.dart',
                  'filename': 'join_plan.dart',
                  'lineno': 12,
                  'colno': 3,
                  'in_app': true,
                },
              ],
            },
          },
        ],
      },
    });
  });

  test('of the text of an error only codes of the system', () {
    Object? value(Object e) {
      final r = errorReport(e, null, time: now, released: true);
      return (((r['exception']! as Map)['values'] as List).single
          as Map)['value'];
    }

    expect(value(PlatformException(code: 'no_gps', message: 'Hana')), 'no_gps');
    expect(value(PlatformException(code: 'Hana is away')), isNull);
    expect(
      value(
        const SocketException('to 192.168.1.4', osError: OSError('Hana', 61)),
      ),
      'errno 61',
    );
    expect(value(StateError('Hana')), isNull);
  });

  test('the address, and what goes there', () {
    final a = ReportAddress.from('https://abc@o1.ingest.de.sentry.io/42')!;
    expect('${a.url}', 'https://o1.ingest.de.sentry.io/api/42/envelope/');
    expect(a.key, 'abc');
    for (final wrong in [
      '',
      'x',
      'http://a@b/1',
      'https://b/1',
      'https://a@b/',
    ]) {
      expect(ReportAddress.from(wrong), isNull, reason: wrong);
    }
    final lines = ReportAddress.envelope('{"event_id":"1f","x":"語"}')
        .split('\n');
    expect(lines, [
      '{"event_id":"1f"}',
      '{"type":"event","length":27}',
      '{"event_id":"1f","x":"語"}',
    ]);
  });

  test('nothing is written or sent before a yes', () async {
    final r = start();
    await r.add(StateError('x'), stack);
    expect((r.asking, r.allowed), (true, null));
    await r.send();
    expect((sent.length, folder.listSync().length), (0, 0));
    await r.answer(send: true);
    expect((sent.length, kept().length, r.asking), (1, 0, false));
    // The next start knows it.
    final next = start();
    expect(next.allowed, isTrue);
    await next.add(StateError('x'), stack);
    expect(sent, hasLength(2));
  });

  test('no means no, and deletes what waits', () async {
    trouble = const SocketException('no internet');
    final r = start();
    await r.answer(send: true);
    await r.add(StateError('x'), stack);
    expect(kept(), hasLength(1));
    await r.answer(send: false);
    expect(kept(), isEmpty);
    trouble = null;
    await r.add(ArgumentError('y'), stack);
    await start().add(ArgumentError('y'), stack);
    expect((sent.length, r.asking), (0, false));
  });

  test('waits for the internet, but not for ever', () async {
    trouble = const SocketException('no internet');
    final r = start();
    await r.answer(send: true);
    await r.add(StateError('x'), stack);
    now = now.add(const Duration(days: 20));
    await r.add(ArgumentError('y'), stack);
    expect(kept(), hasLength(2));
    now = now.add(const Duration(days: 20));
    trouble = null;
    await start().send();
    // The first one is too old.
    expect(sent.single, contains('ArgumentError'));
    expect(kept(), isEmpty);
  });

  test('a busy server is left alone until the next start', () async {
    answer = 429;
    final r = start();
    await r.answer(send: true);
    await r.add(StateError('x'), stack);
    await r.add(ArgumentError('y'), stack);
    await r.send();
    expect((sent.length, kept().length), (1, 2));
    // Refused for another reason: it would be refused again.
    answer = 400;
    await start().send();
    expect((sent.length, kept().length), (3, 0));
  });

  test('an error that comes again and again counts once', () async {
    trouble = const SocketException('no internet');
    final r = start();
    await r.answer(send: true);
    for (var i = 0; i < 50; i++) {
      await r.add(StateError('$i'), stack);
    }
    expect(kept(), hasLength(1));
    for (var i = 0; i < 50; i++) {
      now = now.add(const Duration(seconds: 1));
      await r.add(
        StateError('x'),
        StackTrace.fromString('#0 a$i (dart:x:1:1)'),
      );
    }
    expect(kept(), hasLength(10));
  });

  test('a build without an address never asks', () async {
    final r = ErrorReports(folder, post: null);
    await r.add(StateError('x'), stack);
    await r.answer(send: true);
    expect((r.asking, r.allowed, folder.listSync().length), (false, false, 0));
  });

  testWidgets('errors nobody handles come in, and are still printed', (
    t,
  ) async {
    final before = FlutterError.onError;
    final platform = t.binding.platformDispatcher.onError;
    var shown = 0;
    FlutterError.onError = (_) => shown++;
    final r = start()..listen();
    FlutterError.onError!(FlutterErrorDetails(exception: StateError('x')));
    FlutterError.onError = before;
    t.binding.platformDispatcher.onError = platform;
    await t.pump();
    expect((r.asking, shown), (true, 1));
  });

  for (final (lang, yes) in [('en', true), ('ja', false)]) {
    testWidgets('asks once, and the switch follows, $lang', (t) async {
      t.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      final l = lookupL10n(Locale(lang));
      await t.runAsync(() async {
        final r = start();
        final c = AppController(folder, reports: r);
        await c.begin();
        await t.pumpWidget(
          KaridaMesh(
            c,
            locale: Locale(lang),
            map: SimpleMap.new,
            areas: SimpleAreas(),
          ),
        );
        await t.pump();
        expect(find.text(l.errorAskTitle), findsNothing);
        await r.add(StateError('x'), stack);
        await t.pump();
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        expect(find.text(l.errorAskTitle), findsOneWidget);
        await t.tap(find.text(yes ? l.errorAskYes : l.errorAskNo));
        await t.pump();
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await t.pump(const Duration(seconds: 1));
        expect(find.text(l.errorAskTitle), findsNothing);
        expect((r.allowed, sent.length), (yes, yes ? 1 : 0));
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
        c.dispose();

        await t.pumpWidget(
          MaterialApp(
            locale: Locale(lang),
            theme: MeshTheme.light,
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: L10n.supportedLocales,
            home: AboutScreen(r),
          ),
        );
        await t.pump();
        await t.pump();
        final s = find.byType(Switch);
        await t.scrollUntilVisible(s, 100);
        expect(t.widget<Switch>(s).value, yes);
        await t.ensureVisible(s);
        await t.pump();
        await t.tap(s);
        await t.pump();
        expect(r.allowed, !yes);
        expect(t.takeException(), isNull);
      });
    });
  }
}
