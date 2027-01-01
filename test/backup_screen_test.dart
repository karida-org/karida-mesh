import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:karida_mesh/app/account/account_controller.dart';
import 'package:karida_mesh/app/account/account_scope.dart';
import 'package:karida_mesh/app/account/cloud_settings.dart';
import 'package:karida_mesh/app/account/session_store.dart';
import 'package:karida_mesh/app/app_controller.dart';
import 'package:karida_mesh/app/backup/backup_controller.dart';
import 'package:karida_mesh/app/backup/backup_scope.dart';
import 'package:karida_mesh/app/map/map_settings.dart';
import 'package:karida_mesh/app/map/tracks/track_dialogs.dart';
import 'package:karida_mesh/app/map/tracks/track_pace.dart';
import 'package:karida_mesh/app/map/tracks/track_screen.dart';
import 'package:karida_mesh/app/map/tracks/track_start_sheet.dart';
import 'package:karida_mesh/app/map/tracks/tracks.dart';
import 'package:karida_mesh/data/sync/sync_server.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/log/app_log.dart';
import 'package:karida_mesh/main.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_cloud.dart';
import 'fake_sync_cloud.dart';
import 'simple_areas.dart';
import 'simple_map.dart';
import 'sync_phone.dart';

class _Store implements SessionStore {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String text, {bool fresh = false}) async {}
  @override
  Future<void> clear() async {}
}

void main() {
  for (final (lang, theme) in [
    ('ja', MeshTheme.light),
    ('en', MeshTheme.dark),
  ]) {
    testWidgets('from the first sign-in to deleting, $lang', (t) async {
      final semantics = t.ensureSemantics();
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      final folder = Directory.systemTemp.createTempSync();
      addTearDown(() => folder.deleteSync(recursive: true));
      final l = lookupL10n(Locale(lang));
      final people = FakeCloud()
        ..addPerson('a@example.com')
        ..addPerson('b@example.com');
      final cloud = FakeSyncCloud();
      final phone = Phone(cloud)
        ..set('Car')
        ..record('Walk', 1200);
      final account = AccountController(
        const CloudSettings(
          url: 'https://cloud.test',
          key: 'k',
          site: 'https://site.test',
          backup: true,
        ),
        folder: folder,
        log: AppLog(null),
        store: _Store(),
        client: MockClient(people.call),
      );
      final backup = BackupController(
        phone.db,
        phone.line,
        AppLog(null),
        account: account,
        person: () => account.person,
      );
      final tracks = Tracks(phone.db.tracks);

      Future<void> settle() async {
        for (var i = 0; i < 20; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
      }

      Future<void> tap(String text) async {
        final f = find.text(text).last;
        await t.ensureVisible(f);
        await t.pump();
        await t.tap(f);
        await settle();
      }

      Future<void> signIn(String email) async {
        await t.enterText(find.byType(TextField), email);
        await tap(l.sendCode);
        await t.enterText(find.byType(TextField), people.lastCode);
        await t.pump();
        await tap(l.signIn);
      }

      Finder large(String text) => find.widgetWithText(FilledButton, text);

      bool isOn() =>
          t.widget<SwitchListTile>(find.byType(SwitchListTile)).value;

      await t.pumpWidget(
        AccountScope(
          account,
          child: BackupScope(
            backup,
            child: MaterialApp(
              locale: Locale(lang),
              theme: theme,
              localizationsDelegates: L10n.localizationsDelegates,
              supportedLocales: L10n.supportedLocales,
              home: Scaffold(
                body: Builder(
                  builder: (context) => ListView(
                    children: [
                      const AccountEntry(),
                      TextButton(
                        onPressed: () =>
                            deleteTrack(context, tracks, tracks.all.single),
                        child: const Text('delete'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await account.begin();
      backup.begin();
      await settle();

      await tap('delete');
      expect(find.text(l.deleteWaypointNote), findsOneWidget);
      await tap(l.cancel);

      await tap(l.account);
      expect(find.text(l.backupBefore), findsOneWidget);
      expect(find.text(l.accountNoSync), findsNothing);
      await signIn('a@example.com');

      // The question, and nothing is sent before the yes.
      expect(find.text(l.backupQuestion), findsOneWidget);
      expect(find.text(l.backupOther), findsNothing);
      expect(find.text(l.backupHere(l.backupCount(1, 1))), findsOneWidget);
      expect(find.text(l.backupWhatMore), findsOneWidget);
      expect(find.byType(SwitchListTile), findsNothing);
      expect(large(l.backup), findsOneWidget);
      expect(large(l.backupNotNow), findsNothing);
      await settle();
      expect(phone.line.asked, isEmpty);
      await t.tap(find.byType(BackButton));
      await settle();
      expect(find.text(l.backupAsk), findsOneWidget);
      await tap(l.account);

      // Not now: off, and still nothing is sent. The switch is there for later.
      await tap(l.backupNotNow);
      expect(find.text(l.backupQuestion), findsNothing);
      expect(isOn(), isFalse);
      expect(phone.line.asked, isEmpty);
      await tap(l.backup);
      expect(isOn(), isTrue);

      expect(find.text(l.backupQuestion), findsNothing);
      expect(find.text(l.backupSaved(l.ageNow)), findsOneWidget);
      expect(find.text(l.backupWaypoints(1)), findsOneWidget);
      expect(find.text(l.backupTracks(1)), findsOneWidget);
      expect(cloud.rows, hasLength(2));

      // No internet.
      phone.line.before = (_) => throw BackupProblem(0);
      phone.set('Hut');
      await t.pump(const Duration(milliseconds: 1));
      expect(find.text(l.backupWaits(1)), findsOneWidget);
      await t.pump(BackupController.afterChange);
      await settle();
      expect(find.text(l.backupWaitsNet(1)), findsOneWidget);
      expect(find.textContaining(l.ageNow), findsNothing);
      phone.line.before = null;
      await t.pump(BackupController.firstPause);
      await settle();
      expect(find.text(l.backupSaved(l.ageNow)), findsOneWidget);

      // Deleting on this phone deletes everywhere.
      await t.tap(find.byType(BackButton));
      await settle();
      await tap('delete');
      expect(find.textContaining(l.backupDeletesToo), findsOneWidget);
      await tap(l.cancel);
      await tap(l.account);

      // Off and on again, without a question: it is the same person.
      await tap(l.backup);
      expect(isOn(), isFalse);
      expect(find.text(l.backupOff), findsOneWidget);
      await tap(l.backup);
      expect(isOn(), isTrue);

      await tap(l.backupDelete);
      expect(find.text(l.backupDeleteNote), findsOneWidget);
      await tap(l.cancel);
      expect(cloud.rows, hasLength(3));
      await tap(l.backupDelete);
      await tap(l.deleteArea);
      expect(cloud.ids, isNull);
      expect(find.text(l.backupGone), findsOneWidget);
      expect(isOn(), isFalse);
      expect(phone.names, ['Car', 'Hut']);

      // Another person: "Not now" is the large button, and the switch asks.
      await t.pump(const Duration(seconds: 5));
      await settle();
      await tap(l.signOut);
      await tap(l.signOut);
      await signIn('b@example.com');
      expect(find.text(l.backupOther), findsOneWidget);
      expect(large(l.backup), findsNothing);
      await tap(l.backupNotNow);
      expect(isOn(), isFalse);
      expect(cloud.ids, isNull);
      await tap(l.backup);
      expect(find.text(l.backupOtherAsk), findsOneWidget);
      await tap(l.cancel);
      expect(isOn(), isFalse);
      await tap(l.backup);
      await tap(l.backupOtherYes);
      expect(isOn(), isTrue);
      expect(cloud.rows, hasLength(3));
      semantics.dispose();

      await t.pumpWidget(const SizedBox());
      backup.dispose();
      account.dispose();
      tracks.dispose();
    });
  }

  testWidgets('signed in already: the question opens by itself, once', (
    t,
  ) async {
    final folder = Directory.systemTemp.createTempSync();
    addTearDown(() => folder.deleteSync(recursive: true));
    final people = FakeCloud()..addPerson('a@example.com');
    final account = AccountController(
      const CloudSettings(
        url: 'https://cloud.test',
        key: 'k',
        site: 'https://site.test',
        backup: true,
      ),
      folder: folder,
      log: AppLog(null),
      store: _Store(),
      client: MockClient(people.call),
    );
    final c = AppController(folder);
    final line = FakeSyncLine(FakeSyncCloud());
    final backup = BackupController(
      c.kept,
      line,
      c.log,
      account: account,
      person: () => account.person,
      onArrived: c.onArrived,
    );
    final l = lookupL10n(const Locale('en'));
    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
    }

    await t.pumpWidget(
      AccountScope(
        account,
        child: BackupScope(
          backup,
          child: KaridaMesh(
            c,
            locale: const Locale('en'),
            map: SimpleMap.new,
            areas: SimpleAreas(),
          ),
        ),
      ),
    );
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await account.begin();
    backup.begin();
    await settle();
    expect(find.text(l.backupQuestion), findsNothing);
    await account.requestCode('a@example.com', create: false, language: 'en');
    await account.checkCode('a@example.com', people.lastCode, language: 'en');
    await settle();
    expect(find.text(l.backupQuestion), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await settle();
    expect(find.text(l.backupQuestion), findsNothing);
    expect(find.text(l.backupAsk), findsOneWidget);
    expect(line.asked, isEmpty);

    // The yes on the question itself.
    await t.tap(find.text(l.backupAsk));
    await settle();
    await t.ensureVisible(find.widgetWithText(FilledButton, l.backup));
    await t.pump();
    await t.tap(find.widgetWithText(FilledButton, l.backup));
    await settle();
    expect(backup.isOn, isTrue);
    expect(line.asked, isNotEmpty);

    await t.pumpWidget(const SizedBox());
    backup.dispose();
    account.dispose();
    c.dispose();
  });

  testWidgets('a track that is deleted on another phone while it is open', (
    t,
  ) async {
    final folder = Directory.systemTemp.createTempSync();
    addTearDown(() => folder.deleteSync(recursive: true));
    final phone = Phone(FakeSyncCloud());
    final id = phone.record('Walk', 10);
    final tracks = Tracks(phone.db.tracks);
    final l = lookupL10n(const Locale('en'));
    await t.pumpWidget(
      MaterialApp(
        theme: MeshTheme.light,
        localizationsDelegates: L10n.localizationsDelegates,
        home: TrackScreen(
          tracks,
          id,
          map: SimpleMap.new,
          settings: MapSettings(folder),
        ),
      ),
    );
    expect(find.text(l.shareGpx), findsOneWidget);
    await t.tap(find.byIcon(Icons.delete_outline_rounded));
    await t.pumpAndSettle();
    phone.db.tracks.delete(id);
    tracks.refresh();
    await t.pump();
    await t.tap(find.text(l.cancel));
    await t.pumpAndSettle();
    expect(find.text(l.trackGone), findsOneWidget);
    expect(find.text(l.shareGpx), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
  });

  testWidgets('a track from another phone whose points are not here yet', (
    t,
  ) async {
    final folder = Directory.systemTemp.createTempSync();
    addTearDown(() => folder.deleteSync(recursive: true));
    final cloud = FakeSyncCloud();
    final first = Phone(cloud)..record('Walk', 1200);
    await first.on();
    await first.sync();
    final phone = Phone(cloud);
    await phone.on();
    await phone.cut('points', stored: false);
    final tracks = Tracks(phone.db.tracks);
    final l = lookupL10n(const Locale('en'));
    await t.pumpWidget(
      MaterialApp(
        theme: MeshTheme.light,
        localizationsDelegates: L10n.localizationsDelegates,
        home: TrackScreen(
          tracks,
          tracks.all.single.id,
          map: SimpleMap.new,
          settings: MapSettings(folder),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    expect(find.text(l.trackNotHere), findsOneWidget);
    OutlinedButton button(String text) => t.widget(
      find.ancestor(
        of: find.text(text),
        matching: find.bySubtype<OutlinedButton>(),
      ),
    );
    expect(button(l.showOnMap).onPressed, isNull);
    expect(button(l.shareGpx).onPressed, isNull);

    // Only the first piece, and the file says so.
    var pieces = 1;
    phone.line.before = (name) {
      if (name == 'points' && pieces-- == 0) throw BackupProblem(0);
    };
    await expectLater(phone.sync(), throwsA(isA<BackupProblem>()));
    phone.line.before = null;
    tracks.refresh();
    await t.pump();
    expect(find.text(l.trackNotHere), findsNothing);
    expect(find.text(l.trackPart), findsOneWidget);
    await t.ensureVisible(find.text(l.shareGpx));
    await t.pump();
    await t.tap(find.text(l.shareGpx));
    await t.pumpAndSettle();
    expect(find.textContaining('${l.trackPart}\n\n'), findsOneWidget);
    await t.tap(find.text(l.cancel));
    await t.pumpAndSettle();

    await phone.sync();
    tracks.refresh();
    await t.pump();
    expect(find.text(l.trackPart), findsNothing);
    expect(button(l.showOnMap).onPressed, isNotNull);
  });

  testWidgets('a build without it says nothing about it', (t) async {
    final folder = Directory.systemTemp.createTempSync();
    addTearDown(() => folder.deleteSync(recursive: true));
    final people = FakeCloud()..addPerson('a@example.com');
    final account = AccountController(
      const CloudSettings(
        url: 'https://cloud.test',
        key: 'k',
        site: 'https://site.test',
      ),
      folder: folder,
      log: AppLog(null),
      store: _Store(),
      client: MockClient(people.call),
    );
    final phone = Phone(FakeSyncCloud())..record('Walk', 10);
    final tracks = Tracks(phone.db.tracks);
    final l = lookupL10n(const Locale('en'));
    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
    }

    void silent() {
      for (final text in [
        l.backup,
        l.backupAsk,
        l.backupBefore,
        l.backupQuestion,
        l.backupDelete,
        l.backupTrack,
      ]) {
        expect(find.textContaining(text), findsNothing);
      }
      expect(find.textContaining(l.backupDeletesToo), findsNothing);
      expect(find.byType(SwitchListTile), findsNothing);
    }

    await t.pumpWidget(
      AccountScope(
        account,
        child: BackupScope(
          null,
          child: MaterialApp(
            theme: MeshTheme.light,
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: L10n.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (context) => ListView(
                  children: [
                    const AccountEntry(),
                    TextButton(
                      onPressed: () =>
                          deleteTrack(context, tracks, tracks.all.single),
                      child: const Text('delete'),
                    ),
                    TextButton(
                      onPressed: () => showTrackStart(
                        context,
                        choice: TrackChoice.detailed,
                        device: null,
                        explain: true,
                        rests: false,
                      ),
                      child: const Text('record'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await account.begin();
    await settle();
    silent();

    await t.tap(find.text('delete'));
    await settle();
    expect(find.text(l.deleteWaypointNote), findsOneWidget);
    silent();
    await t.tap(find.text(l.cancel));
    await settle();

    await t.tap(find.text('record'));
    await settle();
    expect(find.text(l.trackStays), findsOneWidget);
    silent();
    Navigator.of(t.element(find.text(l.trackStays))).pop();
    await settle();

    await t.tap(find.text(l.account));
    await settle();
    expect(find.text(l.accountNoSync), findsOneWidget);
    silent();
    await account.requestCode('a@example.com', create: false, language: 'en');
    await account.checkCode('a@example.com', people.lastCode, language: 'en');
    await settle();
    expect(find.text('a@example.com'), findsOneWidget);
    silent();

    await t.pumpWidget(const SizedBox());
    account.dispose();
    tracks.dispose();
  });
}
