import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/backup/backup_controller.dart';
import 'package:karida_mesh/app/backup/backup_scope.dart';
import 'package:karida_mesh/data/mesh_store.dart';
import 'package:karida_mesh/data/sync/sync_notes.dart';
import 'package:karida_mesh/data/sync/sync_server.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/log/app_log.dart';

import 'fake_sync_cloud.dart';
import 'sync_phone.dart';

/// A phone with the real rules about when to save.
class _Phone {
  _Phone(SyncServer cloud) : phone = Phone(cloud) {
    backup = BackupController(
      phone.db,
      phone.line,
      log,
      account: who,
      person: () => who.value,
      onArrived: () => arrived++,
    );
  }
  final Phone phone;
  final log = AppLog(null);
  final who = ValueNotifier<String?>(null);
  late final BackupController backup;
  int arrived = 0;
  List<String> get asked => phone.line.asked;
  MeshStore get db => phone.db;
}

void main() {
  /// Lets [time] pass, and everything that is due then.
  Future<void> wait(WidgetTester t, [Duration time = Duration.zero]) async {
    await t.pump(time);
    for (var i = 0; i < 30; i++) {
      await t.pump();
    }
  }

  void screen(WidgetTester t, AppLifecycleState s) =>
      t.binding.handleAppLifecycleStateChanged(s);

  void away(WidgetTester t) {
    screen(t, AppLifecycleState.inactive);
    screen(t, AppLifecycleState.hidden);
    screen(t, AppLifecycleState.paused);
  }

  void back(WidgetTester t) {
    screen(t, AppLifecycleState.hidden);
    screen(t, AppLifecycleState.inactive);
    screen(t, AppLifecycleState.resumed);
  }

  /// The rest of the code of a test runs in the time of [t].
  void phoneTest(
    String name,
    Future<void> Function(WidgetTester t, FakeSyncCloud cloud, _Phone p) body,
  ) => testWidgets(name, (t) async {
    screen(t, AppLifecycleState.resumed);
    final cloud = FakeSyncCloud();
    final p = _Phone(cloud);
    p.backup.begin();
    await body(t, cloud, p);
    p.backup.dispose();
    await t.pump(const Duration(hours: 1));
  });

  Future<void> on(WidgetTester t, _Phone p, [String who = 'a']) async {
    p.who.value = who;
    p.backup.choose(on: true);
    await wait(t);
  }

  phoneTest('nothing is sent before the answer', (t, cloud, p) async {
    p.phone.set('Car');
    expect(p.backup.asks, isFalse);
    p.who.value = 'a';
    expect(p.backup.asks, isTrue);
    expect(p.backup.isNew, isTrue);
    expect(p.backup.other, isFalse);
    p.backup.shown();
    expect(p.backup.isNew, isFalse);
    p.phone.set('Hut');
    away(t);
    back(t);
    await wait(t, const Duration(minutes: 5));
    expect(p.asked, isEmpty);

    p.backup.choose(on: false);
    p.phone.set('Trap');
    away(t);
    back(t);
    await wait(t, const Duration(minutes: 5));
    expect(p.asked, isEmpty);
    expect(p.backup.asks, isFalse);

    p.backup.choose(on: true);
    expect(p.backup.isRunning, isTrue);
    await wait(t);
    expect(cloud.rows, hasLength(3));
    expect(p.backup.waiting, 0);
    expect(p.backup.savedAt, isNotNull);
    expect(p.arrived, greaterThan(0));
  });

  phoneTest('a change goes a moment later, several together', (
    t,
    cloud,
    p,
  ) async {
    await on(t, p);
    p.asked.clear();
    p.phone.set('Car');
    await wait(t, const Duration(seconds: 2));
    p.phone.set('Hut');
    await wait(t, const Duration(seconds: 2));
    expect(p.asked, isEmpty);
    await wait(t, const Duration(seconds: 1));
    expect(cloud.rows, hasLength(2));
    expect(p.asked, ['push', 'pull']);

    // Put away at once.
    p.phone.set('Trap');
    await wait(t);
    away(t);
    await wait(t);
    expect(cloud.rows, hasLength(3));

    // In the background nothing else asks the internet.
    p.asked.clear();
    await wait(t, const Duration(hours: 2));
    expect(p.asked, isEmpty);
    back(t);
    await wait(t);
    expect(p.asked, ['pull']);
  });

  phoneTest('changed while it ran', (t, cloud, p) async {
    await on(t, p);
    p.phone.line.before = (name) {
      if (name == 'pull') {
        p.phone.line.before = null;
        p.phone.set('Hut');
      }
    };
    p.phone.set('Car');
    await wait(t, BackupController.afterChange);
    expect(cloud.rows, hasLength(1));
    await wait(t, BackupController.afterChange);
    expect(cloud.rows, hasLength(2));
  });

  phoneTest('without internet it tries again at least every minute', (
    t,
    cloud,
    p,
  ) async {
    p.phone.set('Car');
    p.phone.line.before = (_) => throw BackupProblem(0);
    await on(t, p);
    await wait(t, const Duration(seconds: 5));
    await wait(t, const Duration(seconds: 10));
    await wait(t, const Duration(seconds: 20));
    await wait(t, const Duration(seconds: 40));
    expect(p.asked, hasLength(5));
    for (var i = 0; i < 10; i++) {
      await wait(t, const Duration(minutes: 1));
    }
    expect(p.asked, hasLength(15));

    p.phone.line.before = null;
    await wait(t, const Duration(minutes: 1));
    expect(cloud.rows, hasLength(1));
    expect(p.backup.failed, isFalse);
  });

  phoneTest('the long pause of a server error ends with the internet', (
    t,
    cloud,
    p,
  ) async {
    p.phone.set('Car');
    p.phone.line.before = (_) => throw BackupProblem(503);
    await on(t, p);
    for (var i = 0; i < 24 * 60; i++) {
      await t.pump(const Duration(minutes: 1));
    }
    p.phone.line.before = (_) => throw BackupProblem(0);
    await wait(t, BackupController.longestPause);
    p.asked.clear();
    await wait(t, const Duration(minutes: 1));
    expect(p.asked, hasLength(1));
  });

  phoneTest('after an error of the server it tries less and less often', (
    t,
    cloud,
    p,
  ) async {
    p.phone.set('Car');
    p.phone.line.before = (_) => throw BackupProblem(503);
    await on(t, p);
    expect(p.backup.isOn, isTrue);
    expect(p.backup.failed, isTrue);
    expect(p.backup.waiting, 1);
    await wait(t, const Duration(seconds: 5));
    expect(p.asked, hasLength(2));
    await wait(t, const Duration(seconds: 9));
    expect(p.asked, hasLength(2));
    await wait(t, const Duration(seconds: 1));
    expect(p.asked, hasLength(3));
    for (var i = 0; i < 24 * 60; i++) {
      await t.pump(const Duration(minutes: 1));
    }
    expect(p.asked.length, inInclusiveRange(50, 60));

    // Back at the app: at once.
    p.phone.line.before = null;
    away(t);
    back(t);
    await wait(t);
    expect(cloud.rows, hasLength(1));
    expect(p.backup.failed, isFalse);
  });

  phoneTest('signed out it stops, and goes on after signing in again', (
    t,
    cloud,
    p,
  ) async {
    await on(t, p);
    p.who.value = null;
    p.asked.clear();
    p.phone.set('Car');
    await wait(t, const Duration(minutes: 1));
    expect(p.asked, isEmpty);
    expect(p.backup.isReady, isFalse);
    p.who.value = 'a';
    expect(p.backup.asks, isFalse);
    await wait(t);
    expect(cloud.rows, hasLength(1));
  });

  phoneTest('signed out and in again while it ran', (t, cloud, p) async {
    await on(t, p);
    p.phone.set('Car');
    p.phone.line.after = (name) {
      p.phone.line.after = null;
      p.who.value = null;
      p.who.value = 'a';
    };
    await wait(t, BackupController.afterChange);
    await wait(t, BackupController.afterChange);
    expect(p.backup.waiting, 0);
    expect(p.names, ['Car']);
  });

  phoneTest('somebody else is asked, with the switch off', (t, cloud, p) async {
    p.phone.set('Car');
    await on(t, p);
    p.asked.clear();
    p.who.value = null;
    p.who.value = 'b';
    expect(p.backup.asks, isTrue);
    expect(p.backup.other, isTrue);
    expect(p.backup.isOn, isFalse);
    expect(p.backup.savedAt, isNull);
    p.phone.set('Hut');
    away(t);
    back(t);
    await wait(t, const Duration(minutes: 1));
    expect(p.asked, isEmpty);

    // Off, and still somebody else's for the switch later.
    p.backup.choose(on: false);
    expect(p.backup.other, isTrue);

    // The first one is asked again too.
    p.who.value = 'a';
    expect(p.backup.asks, isTrue);
    expect(p.backup.other, isTrue);
    p.backup.choose(on: true);
    expect(p.backup.other, isFalse);
  });

  phoneTest('the person changes while the backup begins', (t, cloud, p) async {
    p.phone.set('Car');
    p.phone.line.after = (name) {
      if (name == 'start') p.who.value = 'b';
    };
    await on(t, p);
    await wait(t, const Duration(minutes: 1));
    expect(cloud.rows, isEmpty);
    expect(p.db.sync.state, isNull);
  });

  phoneTest('switched off while it ran: the rest stays here', (
    t,
    cloud,
    p,
  ) async {
    p.phone.record('Walk', 5000);
    p.phone.line.after = (name) {
      if (name == 'push_points') p.backup.choose(on: false);
    };
    await on(t, p);
    await wait(t, const Duration(minutes: 1));
    expect(p.asked.where((n) => n == 'push_points'), hasLength(1));
    expect(p.backup.isOn, isFalse);

    p.phone.line.after = null;
    p.backup.choose(on: true);
    await wait(t);
    expect(cloud.rows.values.single.complete, isTrue);
    expect(p.backup.waiting, 0);
  });

  phoneTest('deleted from this phone: Cloud is empty, the phone is not', (
    t,
    cloud,
    p,
  ) async {
    p.phone.set('Car');
    await on(t, p);
    final done = p.backup.delete();
    expect(p.backup.deleting, isTrue);
    await wait(t);
    expect(await done, isTrue);
    expect(cloud.ids, isNull);
    expect(p.names, ['Car']);
    expect(p.backup.isOn, isFalse);
    expect(p.backup.wasDeleted, isFalse);
    p.phone.set('Hut');
    away(t);
    back(t);
    await wait(t, const Duration(minutes: 1));
    expect(cloud.ids, isNull);

    p.backup.choose(on: true);
    await wait(t);
    expect(cloud.rows, hasLength(2));
  });

  phoneTest('deleted while it ran: nothing comes after that', (
    t,
    cloud,
    p,
  ) async {
    p.phone.record('Walk', 5000);
    late Future<bool> done;
    p.phone.line.before = (name) {
      if (name != 'push_points') return;
      p.phone.line.before = null;
      done = p.backup.delete();
    };
    await on(t, p);
    await wait(t, const Duration(minutes: 1));
    expect(await done, isTrue);
    expect(p.asked.last, 'delete');
    expect(cloud.ids, isNull);
  });

  phoneTest('not deleted without internet, but off', (t, cloud, p) async {
    p.phone.set('Car');
    await on(t, p);
    p.phone.line.before = (_) => throw BackupProblem(0);
    final done = p.backup.delete();
    await wait(t);
    expect(await done, isFalse);
    expect(p.backup.isOn, isFalse);
    expect(p.backup.deleting, isFalse);
    expect(cloud.rows, hasLength(1));
    p.phone.line.before = null;
    await wait(t, const Duration(minutes: 1));
    final again = p.backup.delete();
    await wait(t);
    expect(await again, isTrue);
  });

  phoneTest('deleted elsewhere: this phone stops and does not fill it again', (
    t,
    cloud,
    p,
  ) async {
    p.phone.set('Car');
    await on(t, p);
    cloud.deleteBackup();
    p.phone.set('Hut');
    await wait(t, BackupController.afterChange);
    expect(p.backup.isOn, isFalse);
    expect(p.backup.wasDeleted, isTrue);
    away(t);
    back(t);
    await wait(t, const Duration(minutes: 1));
    expect(cloud.ids, isNull);
    expect(p.names, ['Car', 'Hut']);

    p.backup.choose(on: true);
    await wait(t);
    expect(p.backup.wasDeleted, isFalse);
    expect(cloud.rows, hasLength(2));
  });

  phoneTest('deleted elsewhere while it was off here: not filled again', (
    t,
    cloud,
    p,
  ) async {
    p.phone.set('Car');
    await on(t, p);
    p.backup.choose(on: false);
    cloud.deleteBackup();
    p.backup.choose(on: true);
    await wait(t);
    expect(p.backup.isOn, isFalse);
    expect(p.backup.wasDeleted, isTrue);
    expect(cloud.rows, isEmpty);

    p.backup.choose(on: true);
    await wait(t);
    expect(cloud.rows, hasLength(1));
    expect(p.names, ['Car']);
  });

  phoneTest('signed out while it is deleted: it is deleted', (
    t,
    cloud,
    p,
  ) async {
    p.phone.set('Car');
    await on(t, p);
    p.phone.line.after = (name) {
      if (name == 'delete') p.who.value = null;
    };
    final done = p.backup.delete();
    await wait(t);
    expect(await done, isTrue);
    p.who.value = 'a';
    await wait(t, const Duration(minutes: 1));
    expect(p.backup.isOn, isFalse);
    expect(cloud.ids, isNull);
  });

  phoneTest('stopped right before sending is not a problem', (
    t,
    cloud,
    p,
  ) async {
    await on(t, p);
    p.phone.set('Car');
    // Before the first connection too.
    p.who.value = 'b';
    final before = p.asked.length;
    p.phone.line.before = (_) => throw BackupStopped();
    p.backup.choose(on: true);
    await wait(t);
    expect(p.asked.skip(before), ['start']);
    expect(p.backup.failed, isFalse);
    p.phone.line.before = null;
    await wait(t, BackupController.afterChange);
    expect(p.backup.waiting, 0);

    p.phone.set('Hut');
    var stops = 2;
    p.phone.line.before = (_) {
      if (stops-- > 0) throw BackupStopped();
    };
    await wait(t, BackupController.afterChange);
    expect(p.backup.failed, isFalse);
    expect(p.backup.waiting, 1);
    await wait(t, BackupController.afterChange * 2);
    expect(p.backup.waiting, 0);
  });

  phoneTest('no promise about the own Cloud before the first connection', (
    t,
    cloud,
    p,
  ) async {
    p.phone.set('Car');
    await on(t, p);
    p.who.value = 'b';
    p.phone.line.before = (_) => throw BackupProblem(0);
    p.backup.choose(on: true);
    await wait(t, const Duration(seconds: 1));
    expect(p.backup.isOn, isTrue);
    late BuildContext context;
    await t.pumpWidget(
      BackupScope(
        p.backup,
        child: Localizations(
          locale: const Locale('en'),
          delegates: L10n.localizationsDelegates,
          child: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await t.pump();
    String? note() => BackupScope.deleteNote(
      context,
      SyncNotes.waypoint,
      p.phone.named('Car').id,
    );
    expect(note(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  phoneTest('deleting does not touch the notes of somebody else', (
    t,
    cloud,
    p,
  ) async {
    p.phone.set('Car');
    await on(t, p);
    p.who.value = null;
    expect(p.backup.deletesLater, isTrue);
    final mine = p.phone.set('Mine');
    bool saved(int id) => p.backup.mayBeSaved(SyncNotes.waypoint, id);
    expect(saved(p.phone.named('Car').id), isTrue);
    expect(saved(mine), isFalse);
    p.phone.drop('Mine');
    p.phone.drop('Car');
    p.who.value = 'b';
    expect(p.backup.deletesLater, isFalse);
    expect(p.backup.deletesForOther, isTrue);
    p.backup.choose(on: false);
    final done = p.backup.delete();
    await wait(t);
    await done;
    expect(p.db.sync.state!.account, 'a');
    expect(p.db.sync.waiting, 1);
  });

  phoneTest('left while it ran, or after a try that failed', (
    t,
    cloud,
    p,
  ) async {
    await on(t, p);
    p.phone.line.before = (name) {
      if (name != 'pull') return;
      p.phone.line.before = null;
      p.phone.set('Hut');
      away(t);
    };
    p.phone.set('Car');
    await wait(t, BackupController.afterChange);
    expect(cloud.rows, hasLength(2));

    back(t);
    await wait(t);
    p.phone.line.before = (_) => throw BackupProblem(0);
    p.phone.set('Trap');
    await wait(t, BackupController.afterChange);
    expect(p.backup.failed, isTrue);
    p.phone.line.before = null;
    away(t);
    await wait(t);
    expect(cloud.rows, hasLength(3));
  });

  phoneTest('a track that is not complete here: not all is saved', (
    t,
    cloud,
    p,
  ) async {
    final b = Phone(cloud);
    b.record('Walk', 2500);
    await b.on();
    await b.sync();
    p.phone.line.before = (name) {
      if (name == 'points' && p.asked.where((n) => n == name).length == 2) {
        throw BackupProblem(0);
      }
    };
    await on(t, p);
    expect(p.backup.isLoading, isTrue);
    p.phone.line.before = null;
    final done = p.backup.delete();
    await wait(t);
    expect(await done, isTrue);
    p.backup.choose(on: true);
    await wait(t);
    // Nobody may ever send the rest. The page says so, and it ends when the
    // track is deleted here or comes back.
    expect(p.backup.isLoading, isFalse);
    expect(p.backup.partial, 1);
    expect(p.backup.savedAt, isNotNull);
    b.db.sync.end('a');
    await b.on();
    await b.sync();
    p.phone.set('Car');
    await wait(t, BackupController.afterChange);
    expect(p.backup.partial, 0);
    expect(p.phone.pointsOf('Walk'), hasLength(2500));
  });

  phoneTest('what Cloud does not take is counted', (t, cloud, p) async {
    cloud.mostWaypoints = 1;
    p.phone.set('Car');
    p.phone.set('Hut');
    await on(t, p);
    expect(p.backup.refused, 1);
    expect(p.backup.waiting, 1);
    expect(p.backup.savedAt, isNull);
  });

  phoneTest('the log has no names, places or people', (t, cloud, p) async {
    p.phone.set('Secret hut', lat: 35.123456);
    p.phone.line.after = (name) {
      if (name == 'push') throw BackupProblem(0);
    };
    await on(t, p, 'person-id');
    final text = p.log.entries.map((e) => e.toLine()).join('\n');
    expect(text, contains('backup_waits'));
    for (final secret in ['Secret', '35.1', 'person-id', cloud.ids!.backup]) {
      expect(text, isNot(contains(secret)));
    }
  });
}

extension on _Phone {
  List<String> get names => phone.names;
}
