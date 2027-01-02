import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/join_confirm_screen.dart';
import 'package:karida_mesh/app/map/tracks/recording_panel.dart';
import 'package:karida_mesh/app/map/tracks/track_bar.dart';
import 'package:karida_mesh/app/map/tracks/track_pace.dart';
import 'package:karida_mesh/app/map/tracks/track_recorder.dart';
import 'package:karida_mesh/app/map/tracks/track_rest.dart';
import 'package:karida_mesh/app/map/tracks/track_start_sheet.dart';
import 'package:karida_mesh/data/mesh_store.dart';
import 'package:karida_mesh/data/track.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/log/app_log.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/proto/meshtastic/channel.pb.dart';
import 'package:karida_mesh/proto/meshtastic/config.pb.dart';
import 'package:karida_mesh/radio/radio_snapshot.dart';
import 'package:karida_mesh/team/team_link.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'simple_areas.dart';
import 'simple_map.dart';
import 'track_phone_mock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  late TrackPhoneMock phone;
  late AppController c;
  late String location;

  /// What Android has asked: only these calls show its question.
  late int asked;
  late bool saver;

  /// An invitation that waits on the phone.
  String? waiting;

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const phoneChannel = MethodChannel('mesh/phone');

  setUp(() {
    folder = Directory.systemTemp.createTempSync();
    phone = TrackPhoneMock(DateTime.now());
    location = 'granted';
    asked = 0;
    saver = false;
    waiting = null;
    messenger.setMockMethodCallHandler(phoneChannel, (m) async {
      return switch (m.method) {
        'location' => () {
          if (m.arguments == true && location == 'denied') asked++;
          return location;
        }(),
        'info' => {'lowPower': saver},
        'takeLink' => waiting,
        _ => throw MissingPluginException(),
      };
    });
  });
  tearDown(() {
    phone.remove();
    messenger.setMockMethodCallHandler(phoneChannel, null);
    folder.deleteSync(recursive: true);
  });

  Future<void> open(
    WidgetTester t, {
    String lang = 'en',
    double scale = 1,
    Size size = const Size(360, 720),
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    c = AppController(folder);
    addTearDown(c.dispose);
    await t.runAsync(c.begin);
    await t.pumpWidget(
      KaridaMesh(
        c,
        locale: Locale(lang),
        map: SimpleMap.new,
        areas: SimpleAreas(),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  }

  Future<void> toMap(WidgetTester t) => tap(t, find.text('Map').last);

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    // The timer of a recording that still runs.
    await c.recorder.finish();
    // After an interruption the app waits a moment before it tells the phone.
    await t.pump(const Duration(seconds: 6));
    expect(t.takeException(), isNull);
  }

  Future<void> walk(WidgetTester t, double metres) async {
    await phone.walk(metres);
    await t.pumpAndSettle();
  }

  Future<void> choose(WidgetTester t) async {
    await tap(t, find.text('Records'));
    await tap(t, find.text('Record my track'));
  }

  Future<void> start(WidgetTester t) async {
    await choose(t);
    await tap(t, find.text('Start recording'));
  }

  /// The first position. The phone looks for it a moment after the start.
  Future<void> found(WidgetTester t) async {
    phone.now = DateTime.now().add(const Duration(milliseconds: 1));
    await phone.walk(0, seconds: 0);
    await t.pumpAndSettle();
    expect(find.text('Recording your track'), findsOneWidget);
  }

  /// A finished track, or an open one, as an earlier start of the app left it.
  void seed({String name = '', bool ended = true, bool paused = false}) {
    final db = MeshStore('${folder.path}/mesh.db');
    final at = DateTime(2026, 12, 26, 8, 40);
    final id = db.tracks.begin(at);
    db.tracks
      ..save(
        id,
        points: [
          for (final (i, part) in const [0, 0, 0, 1, 1].indexed)
            TrackPoint(
              part: part,
              time: at.add(Duration(minutes: i)),
              lat: 30 + i / 1000,
              lon: 139,
              accuracy: 5,
            ),
        ],
        metres: 6840,
        time: const Duration(hours: 3, minutes: 52),
        seen: at.add(const Duration(hours: 4)),
        paused: paused,
        ended: ended ? at.add(const Duration(hours: 4)) : null,
      )
      ..rename(id, name);
    db.close();
  }

  testWidgets('start, pause, continue, finish and name', (t) async {
    await open(t);
    await toMap(t);
    await start(t);
    expect(find.text('Looking for your position'), findsOneWidget);
    await found(t);
    await walk(t, 100);
    expect(find.text('100 m'), findsOneWidget);
    expect(SimpleMap.last.tracks.single.all, hasLength(2));

    await tap(t, find.text('Pause'));
    expect(find.text('Recording paused'), findsOneWidget);
    await tap(t, find.text('Continue'));
    expect(find.text('Recording paused'), findsNothing);

    await tap(t, find.text('Finish'));
    expect(find.text('Track saved'), findsOneWidget);
    expect(find.text('Recording your track'), findsNothing);
    // On the disk already, and so is the name.
    expect(c.tracks.all(), hasLength(1));
    await t.enterText(find.byType(TextField), 'To the hut');
    expect(c.tracks.all().single.name, 'To the hut');
    await t.pumpAndSettle();
    await tap(t, find.text('Done'));
    expect(SimpleMap.last.tracks, isEmpty);
    // The second time there is nothing to explain, only to choose.
    await choose(t);
    expect(find.text('Stays on this phone'), findsNothing);
    await tap(t, find.text('Start recording'));
    expect(c.recorder.state, TrackState.recording);
    await close(t);
  });

  testWidgets('back in front: the first picture has the time of now', (
    t,
  ) async {
    final db = MeshStore('${folder.path}/other.db');
    final r = TrackRecorder(
      db.tracks,
      AppLog(File('${folder.path}/other.jsonl')),
      clock: () => phone.now,
    );
    await t.runAsync(r.begin);
    await r.start();
    await phone.walk(0);
    await t.pumpWidget(
      MaterialApp(
        theme: MeshTheme.light,
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: Scaffold(
          body: Column(
            children: [
              TrackBar(r, onTap: () {}),
              RecordingPanel(r, low: false),
            ],
          ),
        ),
      ),
    );
    expect(find.text('0:00'), findsNWidgets(2));
    for (final s in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    // The phone sleeps, and nothing comes from it.
    phone.now = phone.now.add(const Duration(minutes: 7));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    expect(find.text('0:07'), findsNWidgets(2));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpWidget(const SizedBox());
    await r.finish();
    r.dispose();
    db.close();
  });

  testWidgets('one line on a wide screen: the buttons stay in the middle', (
    t,
  ) async {
    t.view
      ..physicalSize = const Size(1000, 400)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = MeshStore('${folder.path}/other.db');
    final r = TrackRecorder(
      db.tracks,
      AppLog(File('${folder.path}/other.jsonl')),
      clock: () => phone.now,
    );
    await t.runAsync(r.begin);
    await r.start();
    await phone.walk(0);
    await t.pumpWidget(
      MaterialApp(
        theme: MeshTheme.light,
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: Scaffold(body: Column(children: [RecordingPanel(r, low: true)])),
      ),
    );
    final panel = t.getSize(find.byType(RecordingPanel));
    expect((panel.width, panel.height < 100), (1000, true));
    final stop = t.getRect(find.byTooltip('Finish'));
    expect(stop.right, inInclusiveRange(800, 860));
    await t.pumpWidget(const SizedBox());
    await r.finish();
    r.dispose();
    db.close();
  });

  for (final (lang, size) in const [
    ('en', Size(923, 411)),
    ('ja', Size(923, 411)),
    ('en', Size(667, 375)),
    ('ja', Size(600, 360)),
  ]) {
    testWidgets('held sideways: one line on the map, $lang $size', (t) async {
      await open(t);
      await toMap(t);
      await start(t);
      await found(t);
      await walk(t, 1500);
      final l = lookupL10n(Locale(lang));
      t.view.physicalSize = size;
      await t.pumpWidget(
        KaridaMesh(
          c,
          locale: Locale(lang),
          map: SimpleMap.new,
          areas: SimpleAreas(),
        ),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.byType(RecordingLine), findsOneWidget);
      expect(find.byType(RecordingPanel), findsNothing);
      // The line on the map says it already.
      expect(find.text(l.trackRunning), findsOneWidget);
      await tap(t, find.text(l.tabTeam).first);
      expect(find.text(l.trackRunning), findsOneWidget);
      await tap(t, find.text(l.tabMap).first);

      // It stays when a sheet opens beside the map.
      await tap(t, find.text(l.records));
      expect(find.text(l.setHere), findsOneWidget);
      final line = t.getRect(find.byType(RecordingLine));
      expect(line.bottom, lessThanOrEqualTo(size.height));
      // And it can still be read.
      final text = t.getRect(find.text(l.trackRunning));
      expect(text.width, greaterThan(70));
      expect(text.left, greaterThan(line.left));
      Finder button(String word) => find.byTooltip(word).evaluate().isEmpty
          ? find.text(word)
          : find.byTooltip(word);
      await tap(t, button(l.trackPause));
      // That tap also closed the sheet.
      expect(find.text(l.setHere), findsNothing);
      expect(c.recorder.state, TrackState.paused);
      expect(find.text(l.trackPaused), findsOneWidget);
      await tap(t, button(l.trackContinue));
      expect(c.recorder.state, TrackState.recording);
      await tap(t, button(l.trackFinish));
      expect(find.text(l.trackSaved), findsOneWidget);
      expect(find.byType(RecordingLine), findsNothing);

      // The name can be read while the keyboard is there.
      await t.tap(find.byType(TextField));
      t.view.viewInsets = FakeViewPadding(bottom: size.height * 0.55);
      addTearDown(t.view.resetViewInsets);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Ridge');
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      final field = t.getRect(find.byType(TextField));
      expect(field.top, greaterThanOrEqualTo(0));
      expect(field.bottom, lessThanOrEqualTo(size.height * 0.45 + 1));
      await close(t);
    });
  }

  testWidgets('the bar is on every tab and leads to the map', (t) async {
    await open(t);
    await toMap(t);
    await start(t);
    await found(t);
    for (final tab in ['Messages', 'Team', 'Devices']) {
      await tap(t, find.text(tab).last);
      expect(find.text('Recording your track'), findsOneWidget);
    }
    await tap(t, find.text('Recording your track'));
    expect(find.text('Pause').hitTestable(), findsOneWidget);
    // No second one at the same time.
    await tap(t, find.text('Records'));
    expect(find.text('Record my track'), findsNothing);
    expect(find.text('Set a waypoint here'), findsOneWidget);
    await close(t);
  });

  testWidgets('not allowed, or only roughly', (t) async {
    await open(t);
    await toMap(t);
    location = 'denied';
    await start(t);
    expect(find.textContaining('not allowed to use'), findsOneWidget);
    await tap(t, find.text('Close'));
    location = 'granted';
    phone.refuseBegin = 'exact';
    await start(t);
    expect(find.textContaining('exact location'), findsOneWidget);
    await tap(t, find.text('Close'));
    expect(c.recorder.state, TrackState.idle);
    expect(c.tracks.open(), isNull);
    await close(t);
  });

  testWidgets('explains the location before the phone asks', (t) async {
    final use = find.textContaining('Karida Mesh uses your location');
    // Somebody who has seen only the older text.
    File('${folder.path}/map.json')
        .writeAsStringSync('{"trackExplained":true}');
    await open(t);
    await toMap(t);
    location = 'denied';
    for (var i = 0; i < 2; i++) {
      await choose(t);
      expect((use.evaluate().length, asked), (1, i));
      await tap(t, find.text('Start recording'));
      expect(asked, i + 1);
      await tap(t, find.text('Close'));
    }
    location = 'granted';
    await start(t);
    await found(t);
    await tap(t, find.text('Pause'));

    // Taken back during the pause.
    location = 'denied';
    await tap(t, find.text('Continue'));
    expect((use.evaluate().length, asked), (1, 2));
    await tap(t, find.text('Cancel'));
    expect((c.recorder.state, asked), (TrackState.paused, 2));
    location = 'granted';
    await tap(t, find.text('Finish'));
    await tap(t, find.text('Done'));

    // Allowed and read: once is enough, until it is taken back.
    await choose(t);
    expect(use, findsNothing);
    await tap(t, find.byTooltip('Close'));
    location = 'denied';
    await choose(t);
    expect(use, findsOneWidget);
    await close(t);
  });

  testWidgets('warns about the battery saver', (t) async {
    await open(t);
    await toMap(t);
    saver = true;
    await start(t);
    await tap(t, find.text('Cancel'));
    expect(c.recorder.state, TrackState.idle);
    await start(t);
    await tap(t, find.text('Start anyway'));
    expect(c.recorder.state, TrackState.recording);
    await close(t);
  });

  testWidgets('says so when nothing is recorded', (t) async {
    await open(t);
    await toMap(t);
    await start(t);
    await phone.tap('off');
    await t.pumpAndSettle();
    expect(find.textContaining('switched off'), findsOneWidget);
    expect(find.text('Recording your track'), findsNothing);
    expect(phone.calls.last.arguments['text'], contains('location is off'));
    await phone.tap('on');
    await t.pumpAndSettle();
    expect(find.text('Looking for your position'), findsOneWidget);
    await tap(t, find.text('Finish'));
    expect(find.textContaining('No position was found'), findsOneWidget);
    expect(c.tracks.all(), isEmpty);
    await close(t);
  });

  testWidgets('interrupted: asks once, continue', (t) async {
    seed(ended: false);
    await open(t);
    expect(find.text('The recording was interrupted'), findsOneWidget);
    expect(find.textContaining('Dec 26 12:40'), findsOneWidget);
    await tap(t, find.text('Continue recording'));
    expect(c.recorder.state, TrackState.recording);
    // Now on the map, with what there was before.
    expect(find.text('6.8 km'), findsOneWidget);
    await walk(t, 5000);
    expect(SimpleMap.last.tracks.single.gaps, hasLength(2));
    await close(t);
  });

  testWidgets('interrupted: not now, then finish', (t) async {
    seed(ended: false);
    await open(t);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('The recording was interrupted'), findsNothing);
    await tap(t, find.text('Recording interrupted'));
    await tap(t, find.text('Finish here'));
    expect(find.text('Track saved'), findsOneWidget);
    expect(c.tracks.all().single.ended, DateTime(2026, 12, 26, 12, 40));
    await close(t);
  });

  testWidgets('closed during a pause: no question', (t) async {
    seed(ended: false, paused: true);
    await open(t);
    expect(find.text('The recording was interrupted'), findsNothing);
    expect(find.text('Recording paused'), findsOneWidget);
    await close(t);
  });

  group('how exactly', () {
    int every() =>
        phone.calls.lastWhere((c) => c.method == 'listen').arguments as int;

    testWidgets('is chosen at the start and remembered', (t) async {
      await open(t);
      await toMap(t);
      await choose(t);
      expect(find.textContaining('Connect your device first'), findsOneWidget);
      await tap(t, find.text('Same as my device')); // Not possible.
      await tap(t, find.text('Long battery'));
      await tap(t, find.text('Start recording'));
      expect(every(), 30000);
      await found(t);
      await walk(t, 40);
      expect(find.text('0 m'), findsOneWidget);
      await tap(t, find.text('Finish'));
      await tap(t, find.text('Done'));
      await close(t);

      await open(t);
      await toMap(t);
      await start(t);
      expect(every(), 30000);
      await close(t);
    });

    testWidgets('the bar and the panel are calm while GPS rests', (t) async {
      await open(t);
      await toMap(t);
      await start(t);
      await found(t);
      await phone.stand(0, const Duration(minutes: 3));
      await t.pumpAndSettle();
      expect(find.text('Recording, resting'), findsOneWidget);
      expect(find.textContaining('You are standing still'), findsOneWidget);
      await phone.tap('moved');
      await t.pumpAndSettle();
      expect(find.text('Recording your track'), findsOneWidget);
      expect(find.textContaining('You are standing still'), findsNothing);
      await close(t);
    });

    testWidgets('in a building: looking, but no alarm', (t) async {
      final db = MeshStore('${folder.path}/other.db');
      final r = TrackRecorder(
        db.tracks,
        AppLog(File('${folder.path}/other.jsonl')),
        clock: () => phone.now,
      );
      await t.runAsync(r.begin);
      await r.start();
      await phone.stand(0, const Duration(minutes: 3));
      phone.now = phone.now.add(const Duration(minutes: 11));
      await t.pumpWidget(
        MaterialApp(
          theme: MeshTheme.light,
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: Scaffold(
            body: Column(
              children: [
                TrackBar(r, onTap: () {}),
                RecordingPanel(r, low: false),
              ],
            ),
          ),
        ),
      );
      expect(r.signal, TrackSignal.unseen);
      expect(find.text('Looking for your position'), findsOneWidget);
      expect(find.textContaining('normal in a building'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await r.finish();
      r.dispose();
      db.close();
    });

    testWidgets('the device: why it is not possible', (t) async {
      Future<void> says(Config_PositionConfig p, String why) async {
        final device = DevicePace.of(RadioSnapshot()..position = p);
        await t.pumpWidget(
          MaterialApp(
            theme: MeshTheme.light,
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: L10n.supportedLocales,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => showTrackStart(
                  context,
                  choice: TrackChoice.detailed,
                  device: device,
                  explain: false,
                  rests: true,
                ),
                child: const Text('go'),
              ),
            ),
          ),
        );
        await tap(t, find.text('go'));
        expect(find.textContaining(why), findsOneWidget);
        await t.pumpWidget(const SizedBox());
      }

      await says(Config_PositionConfig(), 'at fixed times');
      await says(
        Config_PositionConfig(
          positionBroadcastSmartEnabled: true,
          gpsUpdateInterval: 0xFFFFFFFF,
        ),
        'less often than every 5 min',
      );
      await says(
        Config_PositionConfig(
          positionBroadcastSmartEnabled: true,
          broadcastSmartMinimumDistance: 5000,
          gpsUpdateInterval: 30,
        ),
        'more than 500 m',
      );
    });

    testWidgets('no promise of a rest that never comes', (t) async {
      expect(TrackRest.fits(TrackPace.longBattery), isTrue);
      expect(
        TrackRest.fits(const TrackPace(Duration(minutes: 3), 100)),
        isFalse,
      );
    });

    testWidgets('a phone that cannot rest does not promise it', (t) async {
      phone.feels = false;
      await open(t);
      await toMap(t);
      await choose(t);
      expect(find.textContaining('the recording rests'), findsNothing);
      await close(t);
    });

    for (final (lang, scale) in [
      ('en', 1.3),
      ('ja', 1.3),
      ('en', 2.0),
      ('ja', 2.0),
    ]) {
      testWidgets('fits with large letters, $lang, $scale', (t) async {
        final sheet = ValueNotifier<TrackChoice?>(null);
        addTearDown(sheet.dispose);
        t.view
          ..physicalSize = const Size(320, 560)
          ..devicePixelRatio = 1;
        t.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearAllTestValues);
        final device = DevicePace.of(
          RadioSnapshot()
            ..position = Config_PositionConfig(
              positionBroadcastSmartEnabled: true,
            ),
        );
        await t.pumpWidget(
          MaterialApp(
            theme: MeshTheme.light,
            locale: Locale(lang),
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: L10n.supportedLocales,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () async => sheet.value = await showTrackStart(
                  context,
                  choice: TrackChoice.device,
                  device: device,
                  explain: true,
                  rests: true,
                ),
                child: const Text('go'),
              ),
            ),
          ),
        );
        await tap(t, find.text('go'));
        final l = lookupL10n(Locale(lang));
        // What Google asks for is there at once, above the button.
        final use = t.getRect(find.text(l.trackLocationUse));
        final button = t.getRect(find.text(l.startRecording));
        final view = t.getRect(find.byType(Scrollbar).last);
        expect(use.top, greaterThanOrEqualTo(view.top));
        if (scale == 2) {
          // Too high for this phone: its end is one drag away, and the bar
          // shows that there is more.
          expect(use.bottom - view.bottom, lessThan(view.height * 1.5));
        } else {
          expect(use.bottom, lessThanOrEqualTo(view.bottom));
        }
        expect(view.bottom, lessThanOrEqualTo(button.top));
        await t.ensureVisible(find.textContaining(l.paceDeviceRough));
        await tap(t, find.text(l.startRecording));
        expect(sheet.value, TrackChoice.device);
      });
    }
  });

  group('an invitation is tapped outside of the app', () {
    Future<void> invitation(WidgetTester t) async {
      final team = ChannelSettings(name: 'Hike', psk: List.filled(32, 7));
      c.openLink.value = '${TeamLink([team]).toUri()}';
      await t.pumpAndSettle();
      expect(find.byType(JoinConfirmScreen), findsOneWidget);
    }

    Future<void> back(WidgetTester t) async {
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(JoinConfirmScreen), findsNothing);
      expect(t.takeException(), isNull);
    }

    testWidgets('during a recording: it goes on', (t) async {
      await open(t);
      await toMap(t);
      await start(t);
      await found(t);
      await invitation(t);
      expect(c.recorder.state, TrackState.recording);
      await walk(t, 100);
      expect(c.recorder.metres, closeTo(100, 0.1));
      await back(t);
      expect(find.text('Recording your track'), findsOneWidget);
      expect(find.text('100 m'), findsOneWidget);
      // Finished in the notification while the invitation is there.
      await invitation(t);
      await phone.tap('finish');
      await t.pumpAndSettle();
      expect(find.byType(JoinConfirmScreen), findsOneWidget);
      await back(t);
      expect(find.text('Track saved'), findsOneWidget);
      await close(t);
    });

    testWidgets('while a track waits for its name', (t) async {
      await open(t);
      await toMap(t);
      await start(t);
      await found(t);
      await tap(t, find.text('Finish'));
      await t.enterText(find.byType(TextField), 'To the');
      await invitation(t);
      expect(c.tracks.all().single.name, 'To the');
      await back(t);
      expect(find.text('Track saved'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'To the hut');
      expect(c.tracks.all().single.name, 'To the hut');
      await close(t);
    });

    testWidgets('over the question about a recording: it is asked again', (
      t,
    ) async {
      seed(ended: false);
      await open(t);
      expect(find.text('The recording was interrupted'), findsOneWidget);
      await invitation(t);
      expect(find.text('The recording was interrupted'), findsNothing);
      expect(c.recorder.state, TrackState.interrupted);
      await back(t);
      expect(find.text('The recording was interrupted'), findsOneWidget);
      // The same with a notification about a message.
      c.openTalk.value = 'nobody';
      await t.pumpAndSettle();
      expect(find.text('The recording was interrupted'), findsOneWidget);
      await tap(t, find.text('Continue recording'));
      expect(c.recorder.state, TrackState.recording);
      expect(c.recorder.metres, 6840);
      await close(t);
    });

    testWidgets('over that question, and it cannot be used', (t) async {
      seed(ended: false);
      await open(t);
      c.openLink.value = 'https://karida.jp/join/#nonsense';
      await t.pumpAndSettle();
      expect(find.byType(JoinConfirmScreen), findsNothing);
      expect(find.text('The recording was interrupted'), findsNothing);
      await tap(t, find.text('OK'));
      expect(find.text('The recording was interrupted'), findsOneWidget);
      expect(c.recorder.state, TrackState.interrupted);
      await close(t);
    });

    testWidgets('it starts the app after an interruption', (t) async {
      seed(ended: false);
      final team = ChannelSettings(name: 'Hike', psk: List.filled(32, 7));
      waiting = '${TeamLink([team]).toUri()}';
      await open(t);
      expect(find.byType(JoinConfirmScreen), findsOneWidget);
      await back(t);
      expect(find.text('The recording was interrupted'), findsOneWidget);
      await tap(t, find.text('Finish here'));
      expect(find.text('Track saved'), findsOneWidget);
      await close(t);
    });
  });

  testWidgets('list, details, new name, on the map, delete', (t) async {
    seed(name: 'Traps');
    seed();
    await open(t);
    await toMap(t);
    await tap(t, find.text('Records'));
    await tap(t, find.text('Tracks'));
    // The newest first.
    expect(
      t.getTopLeft(find.text('Track of December 26')).dy,
      lessThan(t.getTopLeft(find.text('Traps')).dy),
    );
    expect(find.text('6.8 km, 3 h 52 min'), findsNWidgets(2));
    await tap(t, find.text('Traps'));
    expect(find.textContaining('08:40 to 12:40'), findsOneWidget);
    await tap(t, find.byTooltip('Change name'));
    await t.enterText(find.byType(TextField), 'Snares');
    await tap(t, find.text('Save'));
    expect(find.text('Snares'), findsOneWidget);

    await tap(t, find.text('Show on map'));
    expect(SimpleMap.last.tracks.single.parts, hasLength(2));
    await tap(t, find.byTooltip('Close'));

    await tap(t, find.text('Records'));
    await tap(t, find.text('Tracks'));
    await tap(t, find.text('Snares'));
    await tap(t, find.byTooltip('Delete'));
    await tap(t, find.text('Cancel'));
    expect(c.tracks.all(), hasLength(2));
    await tap(t, find.byTooltip('Delete'));
    await tap(t, find.text('Delete'));
    expect(find.text('Snares'), findsNothing);
    expect(c.tracks.all(), hasLength(1));
    await close(t);
  });

  testWidgets('a file is made only after a yes', (t) async {
    seed();
    final shared = <String>[];
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    messenger.setMockMethodCallHandler(channel, (m) async {
      final path = ((m.arguments as Map)['paths'] as List).single as String;
      expect(File(path).readAsStringSync(), contains('<trkpt lat="30.0'));
      shared.add(path);
      return 'dev.fluttercommunity.plus/share/dismissed';
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await open(t);
    await toMap(t);
    await tap(t, find.text('Records'));
    await tap(t, find.text('Tracks'));
    await tap(t, find.text('Track of December 26'));
    await tap(t, find.text('Share as GPX file'));
    expect(find.textContaining('exact places'), findsOneWidget);
    await tap(t, find.text('Cancel'));
    expect(shared, isEmpty);
    await tap(t, find.text('Share as GPX file'));
    await tap(t, find.text('Choose an app'));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await t.pumpAndSettle();
    expect(shared.single, endsWith('Track of December 26.gpx'));
    // Nothing stays behind.
    expect(File(shared.single).existsSync(), isFalse);
    await close(t);
  });

  testWidgets('says so when the file cannot be shared', (t) async {
    seed();
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'no'),
    );
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await open(t);
    await toMap(t);
    await tap(t, find.text('Records'));
    await tap(t, find.text('Tracks'));
    await tap(t, find.text('Track of December 26'));
    await tap(t, find.text('Share as GPX file'));
    await tap(t, find.text('Choose an app'));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await t.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    await close(t);
  });

  testWidgets('nothing about tracks on an iPhone yet', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await open(t);
    await toMap(t);
    await tap(t, find.text('Records'));
    expect(find.text('Waypoints'), findsOneWidget);
    expect(find.text('Tracks'), findsNothing);
    expect(find.text('Record my track'), findsNothing);
    await close(t);
    debugDefaultTargetPlatformOverride = null;
  });

  for (final lang in ['ja', 'en']) {
    for (final (size, scale) in const [
      (Size(360, 640), 2.0),
      (Size(740, 360), 1.0),
      (Size(320, 568), 1.3),
    ]) {
      testWidgets('every page fits, $lang, $size, $scale', (t) async {
        final ja = lang == 'ja';
        seed();
        seed(ended: false);
        await open(t, lang: lang, size: size, scale: scale);
        await tap(t, find.text(ja ? '記録を続ける' : 'Continue recording'));
        await phone.tap('off');
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        await phone.tap('finish');
        await t.pumpAndSettle();
        await tap(t, find.text(ja ? '完了' : 'Done'));
        await tap(t, find.text(ja ? '記録' : 'Records'));
        await tap(t, find.text(ja ? '軌跡を記録する' : 'Record my track'));
        await tap(t, find.byTooltip(ja ? '閉じる' : 'Close'));
        await tap(t, find.text(ja ? '記録' : 'Records'));
        await tap(t, find.text(ja ? '軌跡' : 'Tracks'));
        await tap(
          t,
          find.text(ja ? '12月26日の軌跡' : 'Track of December 26').first,
        );
        await tap(t, find.text(ja ? '地図で見る' : 'Show on map'));
        await close(t);
      });
    }
  }
}
