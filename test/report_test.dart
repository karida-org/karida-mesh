import 'dart:async';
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
  Future<void> Function()? meanwhile;
  var answer = 200;
  setUp(() {
    folder = Directory.systemTemp.createTempSync();
    sent = [];
    trouble = null;
    meanwhile = null;
    answer = 200;
    now = DateTime(2026, 12, 29, 12);
  });
  tearDown(() => folder.deleteSync(recursive: true));

  ErrorReports start({Future<Map<String, Object?>> Function()? info}) =>
      ErrorReports(
        folder,
        clock: () => now,
        phone: info ?? () async => phone,
        post: (r, may) async {
          await meanwhile?.call();
          if (!may()) return 0;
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
      'sdk': {
        'name': 'karida-mesh',
        'version': '1',
        'settings': {'infer_ip': 'never'},
      },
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
                  'filename': 'async/timer.dart',
                  'lineno': 20,
                  'colno': 5,
                  'in_app': false,
                },
                {'function': '?', 'in_app': false},
                {
                  'function': 'Team.join',
                  'abs_path': 'package:karida_mesh/team/join_plan.dart',
                  'filename': 'karida_mesh/team/join_plan.dart',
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

    expect(value(PlatformException(code: 'Hana')), isNull);
    expect(
      value(
        const SocketException('to 192.168.1.4', osError: OSError('Hana', 61)),
      ),
      'errno 61',
    );
    expect(value(StateError('Hana')), isNull);
  });

  test('a stack that is no stack does not get in as text', () {
    String report(String stack) => jsonEncode(
      errorReport(
        StateError('x'),
        StackTrace.fromString(stack),
        time: now,
        released: true,
      ),
    );
    final r = report('Hana at 35.4561, 139.1647 key=AQ==\n/Users/hana/x');
    expect(r, isNot(contains('ana')));
    expect(r, isNot(contains('35.4')));
    expect(report(''), isNot(contains('stacktrace')));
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
    final lines = ReportAddress.envelope(
      '{"event_id":"1f","x":"語"}',
      DateTime.utc(2027),
    ).split('\n');
    expect(lines, [
      '{"event_id":"1f","sent_at":"2027-01-01T00:00:00.000Z"}',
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

  test('a no counts at once, also while something is on its way', () async {
    // While the phone tells its model.
    late ErrorReports r;
    r = start(
      info: () async {
        await r.answer(send: false);
        return phone;
      },
    );
    await r.answer(send: true);
    await r.add(StateError('x'), stack);
    expect((sent.length, kept().length), (0, 0));

    // While connecting, with a second one behind it.
    trouble = const SocketException('no internet');
    r = start();
    await r.answer(send: true);
    await r.add(StateError('x'), stack);
    await r.add(ArgumentError('y'), stack);
    trouble = null;
    meanwhile = () => r.answer(send: false);
    await r.send();
    expect((sent.length, kept().length), (0, 0));
  });

  test('a no that cannot be saved still deletes, and is asked again', () async {
    trouble = const SocketException('no internet');
    final r = start();
    await r.answer(send: true);
    await r.add(StateError('x'), stack);
    Process.runSync('chmod', ['444', '${folder.path}/reports.json']);
    await r.answer(send: false);
    expect(kept(), isEmpty);
    expect(start().allowed, isNull);
  });

  test('one that comes in while sending goes out too', () async {
    final r = start();
    await r.answer(send: true);
    meanwhile = () async {
      meanwhile = null;
      await r.add(ArgumentError('y'), stack);
    };
    await r.add(StateError('x'), stack);
    expect((sent.length, kept().length), (2, 0));
  });

  test('a damaged report does not hold up the others', () async {
    trouble = const SocketException('no internet');
    final r = start();
    await r.answer(send: true);
    await r.add(StateError('x'), stack);
    for (final name in ['1-a.json', '2-b.json', '3-c.part']) {
      File('${folder.path}/reports/$name').writeAsStringSync('');
    }
    trouble = null;
    await r.send();
    expect((sent.length, kept().length), (1, 0));
  });

  test('what really goes out, and nothing after a no', () async {
    final before = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = before);
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final bodies = <String>[];
    final headers = <String>[];
    server.listen((q) async {
      bodies.add(await utf8.decodeStream(q));
      q.headers.forEach((name, _) => headers.add(name));
      q.response.statusCode = 429;
      await q.response.close();
    });
    final a = ReportAddress(
      Uri.parse('http://127.0.0.1:${server.port}/api/1/envelope/'),
      'abc',
    );
    const report = '{"event_id":"1f"}';
    expect(await a.post(report, () => false), 0);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bodies, isEmpty);
    expect(await a.post(report, () => true), 429);
    expect(bodies.single, endsWith(report));
    expect(
      headers,
      unorderedEquals([
        'user-agent',
        'content-type',
        'x-sentry-auth',
        'accept-encoding',
        'host',
        'transfer-encoding',
      ]),
    );
    await server.close(force: true);
  });

  test('a phone that does not tell its model', () async {
    final r = start(info: () async => throw StateError('no'));
    await r.answer(send: true);
    await r.add(StateError('x'), stack);
    expect(sent, hasLength(1));
  });

  test('a busy server is left alone for an hour', () async {
    answer = 429;
    final r = start();
    await r.answer(send: true);
    await r.add(StateError('x'), stack);
    await r.add(ArgumentError('y'), stack);
    now = now.add(const Duration(minutes: 59));
    await r.send();
    expect((sent.length, kept().length), (1, 2));
    // Refused for another reason: it would be refused again.
    answer = 400;
    now = now.add(const Duration(minutes: 2));
    await r.send();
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
    t.binding.platformDispatcher.onError = null;
    final a = start()..listen();
    final silent = FlutterErrorDetails(
      exception: StateError('x'),
      silent: true,
    );
    FlutterError.onError!(silent);
    await t.pump();
    final quiet = a.asking;
    FlutterError.onError!(FlutterErrorDetails(exception: StateError('x')));
    await t.pump();
    final loud = a.asking;
    FlutterError.onError = before;
    t.binding.platformDispatcher.onError = null;
    final b = start()..listen();
    FlutterError.onError = before;
    // False: the system prints it.
    final handled = t.binding.platformDispatcher.onError!(
      StateError('x'),
      stack,
    );
    t.binding.platformDispatcher.onError = platform;
    await t.pump();
    expect((quiet, loud, shown), (false, true, 2));
    expect((b.asking, handled), (true, false));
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
        Future<void> frames() async {
          for (var i = 0; i < 4; i++) {
            await t.pump(const Duration(milliseconds: 500));
            await Future<void>.delayed(const Duration(milliseconds: 5));
          }
        }

        // Not over another question, and not while a device is changed.
        final home = t.element(find.byType(NavigationBar));
        unawaited(
          showDialog<void>(
            context: home,
            builder: (_) => const AlertDialog(title: Text('other')),
          ),
        );
        await t.pump();
        await r.add(StateError('x'), stack);
        await frames();
        expect(find.text(l.errorAskTitle), findsNothing);
        c.changing = yes;
        Navigator.of(home).pop();
        await frames();
        if (yes) {
          expect(find.text(l.errorAskTitle), findsNothing);
          c.changing = false;
          c.notifyListeners();
          await frames();
        }
        expect(find.text(l.errorAskTitle), findsOneWidget);
        // A tapped notification closes everything. The question comes back.
        Navigator.of(home).popUntil((x) => x.isFirst);
        await frames();
        expect(find.text(l.errorAskTitle), findsOneWidget);
        await t.tap(find.text(yes ? l.errorAskYes : l.errorAskNo));
        await t.pump();
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await t.pump(const Duration(seconds: 1));
        expect(find.text(l.errorAskTitle), findsNothing);
        expect((r.allowed, sent.length), (yes, yes ? 1 : 0));
        expect(t.takeException(), isNull);
        // Never a second time, but waiting ones go out when the app is back.
        trouble = const SocketException('no internet');
        await r.add(ArgumentError('y'), stack);
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        expect(find.text(l.errorAskTitle), findsNothing);
        trouble = null;
        c.didChangeAppLifecycleState(AppLifecycleState.resumed);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(sent, hasLength(yes ? 2 : 0));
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
