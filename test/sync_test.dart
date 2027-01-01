import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/data/mesh_store.dart';
import 'package:karida_mesh/data/sync/sync_run.dart';
import 'package:karida_mesh/data/sync/sync_server.dart';
import 'package:karida_mesh/data/waypoint.dart';

import 'fake_sync_cloud.dart';
import 'sync_phone.dart';

void main() {
  late FakeSyncCloud cloud;
  late Phone a, b;
  setUp(() async {
    cloud = FakeSyncCloud();
    a = Phone(cloud);
    b = Phone(cloud);
    await a.on();
    await b.on();
  });

  /// Both, until nothing is on its way.
  Future<void> both() async {
    for (var i = 0; i < 3; i++) {
      await a.sync();
      await b.sync();
    }
    expect(a.db.sync.waiting, 0);
    expect(b.db.sync.waiting, 0);
  }

  test('nothing is sent before it is switched on', () async {
    final c = Phone(cloud)..set('Car');
    expect(await c.sync(), SyncEnd.off);
    expect(c.line.asked, isEmpty);
    await c.on();
    c.db.sync.switchOff();
    expect(await c.sync(), SyncEnd.off);
    expect(c.line.asked, ['start']);
  });

  group('waypoints', () {
    test('new, changed and deleted reach the other phone', () async {
      a.set('Car');
      await both();
      expect(b.names, ['Car']);
      b.edit('Car', 'Bus');
      await both();
      expect(a.names, ['Bus']);
      a.drop('Bus');
      await both();
      expect(b.names, isEmpty);
    });

    test('changed on both: both stay, and only one copy', () async {
      a.set('Car');
      await both();
      a.edit('Car', 'A');
      b.edit('Car', 'B');
      await both();
      expect(a.names, ['A', 'B (2)']);
      expect(b.names, a.names);
    });

    test(
      'changed again while it is sent: nothing of the other is lost',
      () async {
        a.set('Car');
        await both();
        b.edit('Car', 'B');
        await b.sync();
        a.edit('Car', 'A1');
        a.line.before = (name) {
          if (name == 'push' && a.names.contains('A1')) a.edit('A1', 'A2');
        };
        await a.sync();
        a.line.before = null;
        await both();
        expect(a.names, ['A2 (2)', 'B']);
        expect(b.names, a.names);
      },
    );

    test('the same change on both is no conflict', () async {
      a.set('Car');
      await both();
      a.edit('Car', 'Bus');
      b.edit('Car', 'Bus');
      await both();
      expect(a.names, ['Bus']);
      expect(b.names, ['Bus']);
    });

    test('changed on one, deleted on the other: the change wins', () async {
      for (final first in [a, b]) {
        final second = first == a ? b : a;
        final name = first == a ? 'One' : 'Two';
        a.set(name);
        await both();
        first.edit(name, '$name!');
        second.drop(name);
        await first.sync();
        await both();
        expect(a.names, contains('$name!'));
        expect(b.names, a.names);
      }
    });

    test('a form that was open meanwhile loses nothing', () async {
      a.set('Car');
      await both();
      final open = a.named('Car');
      b.edit('Car', 'B');
      await both();
      a.save(open, 'A');
      await both();
      expect(a.names, ['A (2)', 'B']);
      expect(b.names, a.names);

      final again = a.named('B');
      b.drop('B');
      await both();
      a.save(again, 'Still here');
      await both();
      expect(b.names, ['A (2)', 'Still here']);
    });

    test('an icon from a newer app stays', () async {
      a.set('Cave');
      await both();
      final row = cloud.rows.values.single;
      row
        ..data = {...row.data!, 'icon': 'cave'}
        ..mark = 'other'
        ..number = ++cloud.counter;
      await both();
      expect(a.named('Cave').kind, WaypointKind.place);
      a.edit('Cave', 'Big cave');
      await both();
      expect(cloud.rows.values.single.data!['icon'], 'cave');
    });

    test('signs that Cloud cannot store do not stop the others', () async {
      a
        ..set('Ca\u0000r\ud83d')
        ..set('x' * 300)
        ..set('Hut');
      await both();
      expect(b.names, ['Car\ufffd', 'Hut', 'x' * 200]);
      expect(a.names, hasLength(3));
      expect(cloud.rows, hasLength(3));
    });

    test('at the limit changes and deletions still go through', () async {
      cloud.mostWaypoints = 1;
      a.set('One');
      await a.sync();
      a.set('Two');
      await a.sync();
      expect(a.db.sync.waiting, 1);
      a.edit('One', 'One!');
      await a.sync();
      await b.sync();
      expect(b.names, ['One!']);
      a.drop('One!');
      await both();
      expect(b.names, ['Two']);
    });
  });

  group('lost on the way', () {
    test('an answer: nothing is doubled', () async {
      a.set('Car');
      await a.cut('push');
      expect(cloud.rows, hasLength(1));
      a.edit('Car', 'Bus');
      await both();
      expect(a.names, ['Bus']);
      expect(b.names, ['Bus']);
    });

    test('an answer, and then it is deleted', () async {
      a.set('Car');
      await a.cut('push');
      a.drop('Car');
      await both();
      expect(a.names, isEmpty);
      expect(b.names, isEmpty);
    });

    test('a request, before Cloud got it', () async {
      a.set('Car');
      await a.cut('push', stored: false);
      await both();
      expect(b.names, ['Car']);
    });

    test('an answer, and the other phone was faster', () async {
      a.set('Car');
      await a.cut('push');
      await b.sync();
      b.edit('Car', 'B');
      await b.sync();
      await both();
      expect(a.names, ['B']);
    });

    test('the app is closed at any moment', () async {
      final folder = Directory.systemTemp.createTempSync();
      addTearDown(() => folder.deleteSync(recursive: true));
      final c = Phone(cloud, db: MeshStore('${folder.path}/mesh.db'));
      await c.on();
      c
        ..set('Car')
        ..record('Walk', 2500);
      for (final step in ['push', 'push_points', 'pull']) {
        await c.cut(step);
        c.db.close();
        c.db = MeshStore('${folder.path}/mesh.db');
      }
      await c.sync();
      expect(c.db.sync.waiting, 0);
      await b.sync();
      expect(b.names, ['Car']);
      expect(b.pointsOf('Walk'), c.pointsOf('Walk'));
      c.db.close();
    });
  });

  group('tracks', () {
    test('every value arrives, also of a long one', () async {
      a
        ..record('None', 0)
        ..record('Short', 3)
        ..record('Full', 2000)
        ..record('Long', 4321);
      await both();
      expect(b.tracks, ['Full', 'Long', 'None', 'Short']);
      for (final name in b.tracks) {
        expect(b.pointsOf(name), a.pointsOf(name));
      }
      expect(b.db.tracks.all().any((t) => t.loading), isFalse);
      final [x, y] = [
        for (final p in [a, b])
          p.db.tracks.all().singleWhere((t) => t.name == 'Long'),
      ];
      expect(
        (y.started, y.ended, y.metres, y.time, y.loading),
        (x.started, x.ended, x.metres, x.time, false),
      );
    });

    test('a recording that is still open is not sent', () async {
      a.db.tracks.begin(t0);
      await both();
      expect(cloud.rows, isEmpty);
      expect(a.db.tracks.open(), isNotNull);
    });

    test('others see it only when it is complete', () async {
      a.record('Walk', 2500);
      await a.cut('push_points');
      await b.sync();
      expect(b.tracks, isEmpty);
      a.line.asked.clear();
      await a.sync();
      // The first piece was stored. Cloud says so, and it goes on from there.
      await both();
      expect(b.pointsOf('Walk'), a.pointsOf('Walk'));
    });

    test('it is marked while points are missing', () async {
      a.record('Walk', 2500);
      await a.sync();
      var asked = 0;
      b.line.before = (name) {
        if (name == 'points' && ++asked == 2) throw BackupProblem(0);
      };
      await expectLater(b.sync(), throwsA(isA<BackupProblem>()));
      b.line.before = null;
      expect(b.db.tracks.all().single.loading, isTrue);
      expect(b.pointsOf('Walk'), hasLength(1000));
      expect(b.db.tracks.open(), isNull);
      await b.sync();
      expect(b.pointsOf('Walk'), a.pointsOf('Walk'));
    });

    test('deleted while its points are on the way', () async {
      a.record('Walk', 2500);
      a.line.after = (name) {
        if (name == 'push_points' && a.tracks.isNotEmpty) {
          a.db.tracks.delete(a.db.tracks.all().single.id);
        }
      };
      await a.sync();
      a.line.after = null;
      await both();
      expect(cloud.rows.values.single.data, isNull);
      expect(cloud.rows.values.single.pieces, isEmpty);

      b.record('Other', 2500);
      await b.sync();
      a.line.after = (name) {
        if (name == 'points' && a.tracks.isNotEmpty) {
          a.db.tracks.delete(a.db.tracks.all().single.id);
        }
      };
      await a.sync();
      a.line.after = null;
      await both();
      expect(b.tracks, isEmpty);
      expect(a.db.tracks.points(2), isEmpty);
    });

    test('renamed on both: the last one. Deleted wins', () async {
      a.record('Walk', 5);
      await both();
      a.db.tracks.rename(a.db.tracks.all().single.id, 'A');
      b.db.tracks.rename(b.db.tracks.all().single.id, 'B');
      await both();
      expect(a.tracks, ['B']);
      expect(b.tracks, ['B']);
      a.db.tracks.rename(a.db.tracks.all().single.id, 'C');
      b.db.tracks.delete(b.db.tracks.all().single.id);
      await b.sync();
      await both();
      expect(a.tracks, isEmpty);
      expect(b.tracks, isEmpty);
    });

    test('Cloud gave up waiting for the rest', () async {
      a.record('Walk', 2500);
      await a.cut('push_points');
      cloud.rows.clear();
      await both();
      expect(b.pointsOf('Walk'), a.pointsOf('Walk'));
    });
  });

  group('a new beginning', () {
    test('an empty phone gets everything and deletes nothing', () async {
      a
        ..set('Car')
        ..record('Walk', 1200);
      await a.sync();
      final c = Phone(cloud);
      await c.on();
      await c.sync();
      expect(c.names, ['Car']);
      expect(c.pointsOf('Walk'), a.pointsOf('Walk'));
      await both();
      expect(a.names, ['Car']);
      expect(a.tracks, ['Walk']);
    });

    test('deleted backup: phones keep theirs and stay off', () async {
      a.set('Car');
      await both();
      cloud.deleteBackup();
      expect(await a.sync(), SyncEnd.gone);
      expect(await a.sync(), SyncEnd.off);
      expect(a.names, ['Car']);
      expect(cloud.rows, isEmpty);

      // Somebody switches it on again, while b knew nothing.
      await a.on();
      await a.sync();
      b.set('From b');
      expect(await b.sync(), SyncEnd.gone);
      expect(b.names, ['Car', 'From b']);
      expect(a.names, ['Car']);
      await b.on();
      await both();
      expect(a.names, ['Car', 'From b']);
      expect(b.names, a.names);
    });

    test('something deleted while it was off does not come back', () async {
      a.set('Car');
      await both();
      a.db.sync.switchOff();
      a.drop('Car');
      await a.on();
      await both();
      expect(b.names, isEmpty);
      expect(a.names, isEmpty);
    });

    test('another account on the same phone, and back', () async {
      a.set('Car');
      await both();
      final otherCloud = FakeSyncCloud();
      final other = Phone(otherCloud, db: a.db);
      await other.on('b');
      await other.sync();
      expect(otherCloud.rows, hasLength(1));
      other.drop('Car');
      await other.sync();
      await a.on();
      await both();
      // Deleted for the other account only.
      expect(a.names, ['Car']);
      expect(b.names, ['Car']);
    });

    test('an answer for an account that is gone changes nothing', () async {
      a.set('Car');
      a.line.after = (name) {
        if (name == 'push') {
          a.db.sync.switchOn('b', (backup: 'x', restore: 'y'));
        }
      };
      expect(await a.sync(), SyncEnd.changed);
      expect(a.db.sync.waiting, 1);
      expect(a.db.sync.state!.account, 'b');
    });

    test('a track deleted in Cloud before this phone joined stays', () async {
      a.record('Walk', 1200);
      await both();
      b.db.sync.startOver();
      a.db.tracks.delete(a.db.tracks.all().single.id);
      await a.sync();
      await b.on();
      await both();
      expect(a.tracks, ['Walk']);
      expect(a.pointsOf('Walk'), b.pointsOf('Walk'));
    });

    test('a copied phone doubles nothing', () async {
      final folder = Directory.systemTemp.createTempSync();
      addTearDown(() => folder.deleteSync(recursive: true));
      final first = MeshStore('${folder.path}/1.db');
      final c = Phone(cloud, db: first)
        ..set('Car')
        ..record('Walk', 1200);
      await c.on();
      await c.sync();
      c.edit('Car', 'Bus');
      await c.cut('push', stored: false);
      first.close();
      File('${folder.path}/1.db').copySync('${folder.path}/2.db');
      c.db = MeshStore('${folder.path}/1.db');
      final d = Phone(cloud, db: MeshStore('${folder.path}/2.db'));
      await c.sync();
      await d.sync();
      await c.sync();
      expect(c.names, ['Bus']);
      expect(d.names, ['Bus']);
      expect(d.tracks, ['Walk']);
      c.db.close();
      d.db.close();
    });
  });

  group('Cloud was restored from a copy', () {
    test('what is missing comes again, what was deleted goes', () async {
      a
        ..set('Old')
        ..set('Goes')
        ..record('Walk', 1200);
      await both();
      final copy = cloud.copy();
      a
        ..edit('Old', 'Newer')
        ..drop('Goes')
        ..set('New')
        ..record('Second', 1500);
      await a.sync();
      cloud.restoreFrom(copy);
      await both();
      await both();
      expect(a.names, containsAll(['New', 'Newer']));
      expect(a.names, isNot(contains('Goes')));
      expect(b.names, a.names);
      expect(b.tracks, ['Second', 'Walk']);
      expect(b.pointsOf('Second'), a.pointsOf('Second'));
    });

    test('an old version on one phone does not replace a newer one', () async {
      a.set('Old');
      await both();
      final copy = cloud.copy();
      b.edit('Old', 'Newer');
      await b.sync();
      cloud.restoreFrom(copy);
      await both();
      expect(a.names, ['Newer']);
      expect(b.names, ['Newer']);
    });

    test('a change that was on its way is not lost', () async {
      a.set('Old');
      await both();
      final copy = cloud.copy();
      a.edit('Old', 'A');
      await a.cut('push', stored: false);
      cloud.restoreFrom(copy);
      b.drop('Old');
      await b.sync();
      await both();
      expect(a.names, ['A']);
      expect(b.names, ['A']);
    });
  });

  group('after the review', () {
    /// b has only the first 1000 of 2500 points.
    Future<void> half() async {
      a.record('Walk', 2500);
      await a.sync();
      var asked = 0;
      b.line.before = (name) {
        if (name == 'points' && ++asked == 2) throw BackupProblem(0);
      };
      await expectLater(b.sync(), throwsA(isA<BackupProblem>()));
      b.line.before = null;
    }

    test('half a track never becomes a whole one: new backup', () async {
      await half();
      cloud.deleteBackup();
      await b.sync();
      await b.on();
      await b.sync();
      expect(cloud.rows, isEmpty);
      expect(b.db.sync.waiting, 0);
      expect(b.pointsOf('Walk'), hasLength(1000));
      b.db.tracks.rename(b.db.tracks.all().single.id, 'Ridge');
      await b.sync();
      await a.sync();
      await a.on();
      await both();
      expect(b.tracks, ['Ridge']);
      expect(a.tracks, ['Ridge']);
      expect(b.pointsOf('Ridge'), a.pointsOf('Ridge'));
      expect(b.pointsOf('Ridge'), hasLength(2500));
    });

    test('half a track never becomes a whole one: restored', () async {
      final copy = cloud.copy();
      await half();
      cloud.restoreFrom(copy);
      await b.sync();
      expect(cloud.rows, isEmpty);
      await both();
      expect(b.pointsOf('Walk'), a.pointsOf('Walk'));
      expect(b.pointsOf('Walk'), hasLength(2500));

      b.db.tracks.delete(b.db.tracks.all().single.id);
      await both();
      expect(a.tracks, isEmpty);
    });

    test('a phone that was offline does not replace newer things', () async {
      a
        ..set('Old')
        ..set('Goes')
        ..record('Walk', 5);
      await both();
      b
        ..edit('Old', 'New')
        ..drop('Goes');
      b.db.tracks.rename(b.db.tracks.all().single.id, 'Ridge');
      await b.sync();
      cloud.restoreFrom(cloud.copy());
      await both();
      expect(a.names, containsAll(['New']));
      expect(a.names, isNot(contains('Goes')));
      expect(b.names, a.names);
      expect(a.tracks, ['Ridge']);
      expect(b.tracks, ['Ridge']);
    });

    test('an old deletion does not remove what was changed later', () async {
      a.set('Car');
      await both();
      b.edit('Car', 'Bus');
      await b.sync();
      a.drop('Car');
      await a.cut('push');
      cloud.restoreFrom(cloud.copy());
      await both();
      expect(a.names, ['Bus']);
      expect(b.names, ['Bus']);
    });

    test('restored twice before the phone came back', () async {
      a.set('Old');
      await both();
      cloud.restoreFrom(cloud.copy());
      b.edit('Old', 'New');
      await b.sync();
      cloud.restoreFrom(cloud.copy());
      await both();
      expect(b.names, contains('New'));
      expect(a.names, b.names);
    });

    test('a second restore takes back what came after the first', () async {
      a
        ..set('Old')
        ..set('Goes');
      await both();
      cloud.restoreFrom(cloud.copy());
      await both();
      final copy = cloud.copy();
      a
        ..edit('Old', 'New')
        ..drop('Goes');
      await both();
      cloud.restoreFrom(copy);
      await both();
      await both();
      expect(a.names, ['New']);
      expect(b.names, ['New']);
    });

    test('a copy from before an earlier restore proves nothing', () async {
      a.set('Old');
      await both();
      final copy = cloud.copy();
      cloud.restoreFrom(copy);
      await both();
      cloud.restoreFrom(copy);
      b.edit('Old', 'New');
      await b.sync();
      a.edit('Old', 'Mine');
      await both();
      await both();
      expect(a.names.join(), allOf(contains('New'), contains('Mine')));
      expect(b.names, a.names);
    });

    test('a name given before the restore is not lost', () async {
      a.record('Walk', 5);
      await a.cut('push');
      a.db.tracks.rename(a.db.tracks.all().single.id, 'Mine');
      cloud.restoreFrom(cloud.copy());
      await both();
      expect(a.tracks, ['Mine']);
      expect(b.tracks, ['Mine']);
    });

    test('somebody else is signed in: nothing is sent or forgotten', () async {
      a.set('Car');
      await both();
      a
        ..drop('Car')
        ..account = 'b';
      a.line.asked.clear();
      expect(await a.sync(), SyncEnd.changed);
      a.account = null;
      expect(await a.sync(), SyncEnd.changed);
      expect(a.line.asked, isEmpty);
      a.account = 'a';
      await both();
      expect(b.names, isEmpty);
    });

    test('"saved" only when nothing is waiting', () async {
      cloud.mostWaypoints = 1;
      a
        ..set('One')
        ..set('Two');
      await a.sync();
      expect(a.db.sync.state!.saved, isNull);
      a.drop('Two');
      await a.sync();
      expect(a.db.sync.state!.saved, isNotNull);
    });

    test('a long name keeps the number of the copy', () async {
      a.set('x' * 200);
      await both();
      a.save(a.db.waypoints.all().single, '${'x' * 199}a');
      b.save(b.db.waypoints.all().single, '${'x' * 199}b');
      await both();
      expect(a.names, b.names);
      expect(a.names.where((n) => n.endsWith(' (2)')), hasLength(1));
    });

    test('a waypoint of the team stays on the map of its sender', () async {
      a.set('Meet');
      await both();
      final sent = a.named('Meet').id;
      a.sentToTeam(sent);
      b.edit('Meet', 'B');
      a.edit('Meet', 'A');
      await b.sync();
      await both();
      expect(a.team, [a.named('A (2)').id]);
      b.drop('A (2)');
      await both();
      expect(a.team, [null]);
    });
  });

  // More of them: --dart-define=SYNC_RUNS=400
  const runs = int.fromEnvironment('SYNC_RUNS', defaultValue: 40);
  for (var seed = 0; seed < runs; seed++) {
    test(
      'three phones, random changes and lost answers ($seed)',
      () => randomDay(FakeSyncCloud(), Random(seed)),
    );
    test('the same, and Cloud gets old copies back ($seed)', () async {
      final cloud = FakeSyncCloud();
      await cloud.start();
      var old = cloud.copy();
      var times = 0;
      await randomDay(
        cloud,
        Random(seed),
        deletions: seed.isOdd,
        restore: () {
          if ((times++).isOdd) cloud.restoreFrom(old);
          old = cloud.copy();
        },
      );
    });
  }
}
