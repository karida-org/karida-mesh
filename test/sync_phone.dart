import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/data/mesh_store.dart';
import 'package:karida_mesh/data/sync/sync_run.dart';
import 'package:karida_mesh/data/sync/sync_server.dart';
import 'package:karida_mesh/data/team_waypoint.dart';
import 'package:karida_mesh/data/track.dart';
import 'package:karida_mesh/data/waypoint.dart';

import 'fake_sync_cloud.dart';

final t0 = DateTime(2026, 12, 29, 9);

class Phone {
  Phone(SyncServer cloud, {MeshStore? db, this.random})
    : db = db ?? MeshStore.inMemory(),
      line = FakeSyncLine(cloud, random);
  final Random? random;
  MeshStore db;
  final FakeSyncLine line;

  /// Who is signed in.
  String? account = 'a';

  Future<void> on([String who = 'a']) async {
    account = who;
    db.sync.switchOn(who, await line.start());
  }

  Future<SyncEnd> sync() =>
      SyncRun(db.sync, db.tracks, line, account: () => account).go();

  /// The answer to the next [name] never arrives.
  Future<void> cut(String name, {bool stored = true}) async {
    void lost(String n) {
      if (n == name) throw BackupProblem(0);
    }

    stored ? line.after = lost : line.before = lost;
    await expectLater(sync(), throwsA(isA<BackupProblem>()));
    line.after = line.before = null;
  }

  int set(String name, {double lat = 35.1, DateTime? made}) => db.waypoints
      .save(Waypoint(lat: lat, lon: 139, name: name, made: made ?? t0));

  Waypoint named(String name) =>
      db.waypoints.all().singleWhere((w) => w.name == name);

  void edit(String from, String to) => save(named(from), to);

  int save(Waypoint w, String name) => db.waypoints.save(
    Waypoint(
      id: w.id,
      lat: w.lat,
      lon: w.lon,
      name: name,
      kind: w.kind,
      note: w.note,
      made: w.made,
      arrived: w.arrived,
    ),
  );

  void drop(String name) => db.waypoints.delete(named(name).id);

  int record(String name, int points, {DateTime? at}) {
    final start = at ?? t0;
    final id = db.tracks.begin(start);
    db.tracks.save(
      id,
      points: [
        for (var i = 0; i < points; i++)
          TrackPoint(
            part: i ~/ 1500,
            time: start.add(Duration(seconds: i)),
            lat: 35 + i / 30000,
            lon: 139 + i / 7000,
            accuracy: 4.5,
            height: i.isEven ? 812.25 : null,
            seaHeight: i % 3 == 0 ? 775 : null,
          ),
      ],
      metres: points * 1.3,
      time: Duration(seconds: points),
      seen: start,
      paused: false,
      ended: start.add(Duration(seconds: points)),
    );
    db.tracks.rename(id, name);
    return id;
  }

  void sentToTeam(int own) => db.teamWaypoints.save(
    TeamWaypoint(
      talk: 'c:team',
      id: 7,
      lat: 35,
      lon: 139,
      name: 'Meet',
      note: '',
      kind: WaypointKind.place,
      from: 1,
      time: DateTime.now(),
      own: own,
    ),
  );

  /// Which own ones they belong to.
  List<int?> get team => [
    for (final w in db.teamWaypoints.all('c:team')) w.own,
  ];

  List<String> get names =>
      [for (final w in db.waypoints.all()) w.name]..sort();
  List<String> get tracks => [for (final t in db.tracks.all()) t.name]..sort();
  List<List<Object?>> pointsOf(String name) => [
    for (final p in db.tracks.points(
      db.tracks.all().singleWhere((t) => t.name == name).id,
    ))
      p.toList(),
  ];
}

/// Three phones of one account, with random changes and lost answers. Every
/// text a person wrote must be on all phones at the end, unless somebody who
/// saw it changed or deleted it. With [together] they all use [cloud] at the
/// same moment.
///
/// With [restore] it is called now and then, and Cloud gets an old copy back.
/// Then something deleted may be there again, and a copy too many. Without
/// [deletions] every text must still be there. With them it can be missing:
/// somebody deleted the old version before the phone with the newer one was
/// back, and a deletion counts.
Future<void> randomDay(
  SyncServer cloud,
  Random random, {
  int steps = 150,
  bool together = false,
  void Function()? restore,
  bool deletions = true,
}) async {
  final phones = [for (var i = 0; i < 3; i++) Phone(cloud, random: random)];
  for (final p in phones) {
    await p.on();
  }
  final alive = <String>{}, lostTracks = <String>{}, walks = <String>{};
  var n = 0;
  String plain(String name) => name.split(' ').first;
  for (var step = 0; step < steps; step++) {
    final p = phones[random.nextInt(3)];
    void change() {
      final all = p.db.waypoints.all();
      final some = all.isEmpty ? null : all[random.nextInt(all.length)];
      switch (random.nextInt(8)) {
        case 0 || 1:
          alive.add('w$n');
          p.set('w${n++}');
        case 2 || 3 || 4 when some != null:
          alive
            ..remove(plain(some.name))
            ..add('w$n');
          p.save(some, 'w${n++}');
        case 5 when some != null && deletions:
          alive.remove(plain(some.name));
          p.db.waypoints.delete(some.id);
        case 6:
          final started = t0.add(Duration(minutes: n++));
          walks.add('$started');
          p.record('t$n', random.nextInt(2300), at: started);
        case 7:
          final t = p.db.tracks.all();
          if (t.isEmpty) return;
          final one = t[random.nextInt(t.length)];
          if (random.nextInt(4) == 0 && deletions) {
            lostTracks.add('${one.started}');
            p.db.tracks.delete(one.id);
          } else {
            p.db.tracks.rename(one.id, 't${n++}');
          }
      }
    }

    if (random.nextInt(25) == 0) restore?.call();
    if (random.nextInt(3) > 0) {
      change();
      continue;
    }
    // Sometimes the person goes on while it runs.
    void meanwhile(String _) {
      if (random.nextInt(6) == 0) change();
    }

    p.line
      ..before = meanwhile
      ..after = meanwhile;
    Future<void> sync(Phone p) async {
      try {
        await p.sync();
      } on BackupProblem {
        // Later.
      }
    }

    await Future.wait([
      for (final x in together ? phones : [p]) sync(x),
    ]);
    p.line.before = p.line.after = null;
  }

  final calm = [for (final p in phones) Phone(cloud, db: p.db)];
  for (var i = 0; i < 5; i++) {
    for (final p in calm) {
      await p.sync();
    }
  }
  String all(Phone p) => [
    for (final w in p.db.waypoints.all()) '${w.name} ${w.lat}',
    for (final t in p.db.tracks.all())
      '${t.started} ${t.name} ${t.loading} ${p.db.tracks.points(t.id).map((x) => x.toList())}',
  ].join('\n');
  for (final p in calm) {
    expect(p.db.sync.waiting, 0);
    expect((all(p).split('\n')..sort()), (all(calm.first).split('\n')..sort()));
    final names = [for (final w in p.names) plain(w)];
    final started = [for (final t in p.db.tracks.all()) '${t.started}'];
    final kept = walks.difference(lostTracks);
    if (restore == null) {
      expect(names..sort(), alive.toList()..sort());
      expect(started..sort(), kept.toList()..sort());
    } else {
      if (!deletions) expect(names, containsAll(alive));
      expect(started.toSet(), hasLength(started.length));
      expect(started, containsAll(kept));
    }
  }
}
