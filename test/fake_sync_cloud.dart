import 'dart:convert';
import 'dart:math';

import 'package:karida_mesh/data/sync/sync_ids.dart';
import 'package:karida_mesh/data/sync/sync_server.dart';

typedef CloudCopy = ({
  Map<String, Json> rows,
  Map<String, String> accepted,
  int counter,
  List<String> restores,
});

class CloudRow {
  CloudRow(this.kind, this.id);
  final String kind, id;
  late String mark, restore;
  late int number;
  Json? data; // Null: deleted.
  final pieces = <int, List<Object?>>{};
  bool complete = true;
}

/// Karida Cloud for tests: one account, with the rules that the functions in
/// the database have too. See the description there.
class FakeSyncCloud implements SyncServer {
  final rows = <String, CloudRow>{};
  final accepted = <String, String>{};
  Backup? ids;
  int counter = 0;
  int mostWaypoints = 2000;

  /// All restore ids in their order, the present one last.
  var restores = <String>[];

  void _newRestore() {
    ids = (backup: ids!.backup, restore: SyncIds.random());
    restores = [...restores, ids!.restore];
  }

  /// Is the version of [r] from a time that the phone knew?
  bool _knew(CloudRow r, Json? repeat) {
    if (repeat == null || r.restore == ids!.restore) return false;
    final row = restores.indexOf(r.restore);
    return row >= 0 &&
        row <= restores.indexOf(repeat['restore']! as String) &&
        r.number <= (repeat['seen']! as int);
  }

  Json item(CloudRow r) => {
    'kind': r.kind,
    'id': r.id,
    'mark': r.mark,
    'deleted': r.data == null,
    'data': r.data,
  };

  @override
  Future<void> delete() async => deleteBackup();

  void deleteBackup() {
    rows.clear();
    accepted.clear();
    counter = 0;
    ids = null;
  }

  /// What a copy of the database holds.
  CloudCopy copy() => (
    rows: {
      for (final r in rows.values)
        r.id: jsonDecode(
          jsonEncode({
            ...item(r),
            'number': r.number,
            'restore': r.restore,
            'complete': r.complete,
            'pieces': {for (final e in r.pieces.entries) '${e.key}': e.value},
          }),
        ) as Json,
    },
    accepted: {...accepted},
    counter: counter,
    restores: restores,
  );

  void restoreFrom(CloudCopy old) {
    rows.clear();
    accepted
      ..clear()
      ..addAll(old.accepted);
    for (final o in old.rows.values) {
      final r = rows[o['id']! as String] =
          CloudRow(o['kind']! as String, o['id']! as String)
            ..mark = o['mark']! as String
            ..restore = o['restore']! as String
            ..number = o['number']! as int
            ..data = o['data'] as Json?
            ..complete = o['complete']! as bool;
      (o['pieces']! as Json).forEach(
        (k, v) => r.pieces[int.parse(k)] = v! as List<Object?>,
      );
    }
    counter = old.counter;
    restores = old.restores;
    _newRestore();
  }

  void _write(CloudRow r, Json? data) {
    r
      ..data = data
      ..mark = SyncIds.random()
      ..number = ++counter
      ..restore = ids!.restore;
    if (data == null) r.pieces.clear();
  }

  static int? next(CloudRow r) {
    if (r.kind != 'track' || r.data == null || r.complete) return null;
    for (var i = 0; ; i++) {
      if (!r.pieces.containsKey(i)) return i;
    }
  }

  Json change(Json c) {
    final id = c['id']! as String;
    final name = {'change': c['change']};
    final old = rows[id];
    Json saved(CloudRow r, [String? mark]) => {
      ...name,
      'result': 'saved',
      'mark': mark ?? r.mark,
      if (r.kind == 'track') 'next': next(r),
    };
    final before = accepted[c['change']];
    if (before != null) {
      if (old != null) return saved(old, before);
      return {...name, 'result': 'saved', 'mark': before, 'next': 0};
    }
    Json accept(CloudRow r, Json? data) {
      _write(r, data);
      accepted[c['change']! as String] = r.mark;
      return saved(r);
    }

    Json conflict() => {...name, 'result': 'conflict', 'current': item(old!)};
    final track = c['kind'] == 'track';
    final data = c['data'] as Json?;
    final put = c['op'] == 'put';
    if (put && !track && old?.data == null) {
      final now = rows.values.where(
        (r) => r.kind == 'waypoint' && r.data != null,
      );
      if (now.length >= mostWaypoints) {
        return {...name, 'result': 'refused', 'reason': 'limit'};
      }
    }
    if (old == null) {
      final r = rows[id] = CloudRow(c['kind']! as String, id)
        ..complete = !put || !track || data!['points'] == 0;
      return accept(r, data);
    }
    final repeat = c['repeat'] as Json?;
    final newer = old.mark == c['mark'] || _knew(old, repeat);
    if (track) {
      if (!put) return old.data == null ? saved(old) : accept(old, null);
      if (old.data == null) return conflict();
      if (old.data!['name'] == data!['name']) return saved(old);
      if (c['mark'] == null || repeat != null && !newer) return conflict();
      return accept(old, {...old.data!, 'name': data['name']});
    }
    if (!put) {
      if (old.data == null) return saved(old);
      return newer ? accept(old, null) : conflict();
    }
    if (old.data != null && jsonEncode(old.data) == jsonEncode(data)) {
      return saved(old);
    }
    return newer ? accept(old, data) : conflict();
  }

  Future<T> _as<T>(Backup b, T Function() work) async {
    await null;
    if (ids?.backup != b.backup) throw BackupGone();
    if (ids!.restore != b.restore) throw BackupRestored(ids!.restore);
    // As text, so that nothing is shared.
    return (jsonDecode(jsonEncode({'x': work()})) as Json)['x'] as T;
  }

  @override
  Future<Backup> start() async {
    if (ids == null) {
      ids = (backup: SyncIds.random(), restore: SyncIds.random());
      restores = [ids!.restore];
    }
    return ids!;
  }

  @override
  Future<List<Json>> push(Backup b, List<Json> changes) async =>
      (await _as<List<Object?>>(
        b,
        () => [
          for (final c in jsonDecode(jsonEncode(changes)) as List)
            change(c as Json),
        ],
      )).cast<Json>();

  @override
  Future<Json> pushPoints(
    Backup b,
    String track,
    int piece,
    List<Object?> points,
  ) => _as(b, () {
    final r = rows[track];
    Json no(String why) => {'result': 'refused', 'reason': why};
    if (r == null) return no('unknown');
    if (r.data == null) return no('deleted');
    if (r.complete) return no('complete');
    final all = r.data!['points']! as int;
    if (points.length != min(pieceSize, all - piece * pieceSize)) {
      return no('invalid');
    }
    r.pieces.putIfAbsent(
      piece,
      () => jsonDecode(jsonEncode(points)) as List<Object?>,
    );
    if (r.pieces.length == (all / pieceSize).ceil()) {
      r
        ..complete = true
        ..restore = ids!.restore
        ..number = ++counter;
    }
    return {'result': 'saved', 'next': next(r)};
  });

  @override
  Future<Json> pull(Backup b, int since) => _as(b, () {
    if (since > counter) {
      _newRestore();
      throw BackupRestored(ids!.restore);
    }
    final found =
        rows.values
            .where((r) => r.number > since && (r.data == null || r.complete))
            .toList()
          ..sort((x, y) => x.number.compareTo(y.number));
    final some = found.take(3).toList();
    final more = found.length > some.length;
    return {
      'items': [for (final r in some) item(r)],
      'last': more ? some.last.number : counter,
      'more': more,
    };
  });

  @override
  Future<List<Object?>?> points(Backup b, String track, int piece) =>
      _as(b, () {
        final r = rows[track];
        return r == null || !r.complete ? null : r.pieces[piece];
      });
}

/// The line of one phone to [_server]. It can break at any moment.
class FakeSyncLine implements SyncServer {
  FakeSyncLine(this._server, [this.random]);
  final SyncServer _server;

  /// With it about one of five requests gets lost, half of them only after
  /// Cloud has done them.
  final Random? random;

  /// Called before and after Cloud does something, `name` is the function.
  void Function(String name)? before, after;
  final asked = <String>[];

  Future<T> _do<T>(
    String name,
    Future<T> Function() work, {
    bool mayBreak = true,
  }) async {
    asked.add(name);
    await null;
    before?.call(name);
    if (mayBreak && random?.nextInt(10) == 0) throw BackupProblem(0);
    final result = await work();
    after?.call(name);
    if (mayBreak && random?.nextInt(10) == 0) throw BackupProblem(0);
    return result;
  }

  @override
  Future<Backup> start() => _do('start', _server.start, mayBreak: false);

  @override
  Future<void> delete() => _do('delete', _server.delete, mayBreak: false);

  @override
  Future<List<Json>> push(Backup b, List<Json> changes) =>
      _do('push', () => _server.push(b, changes));

  @override
  Future<Json> pushPoints(
    Backup b,
    String track,
    int piece,
    List<Object?> points,
  ) => _do('push_points', () => _server.pushPoints(b, track, piece, points));

  @override
  Future<Json> pull(Backup b, int since) =>
      _do('pull', () => _server.pull(b, since));

  @override
  Future<List<Object?>?> points(Backup b, String track, int piece) =>
      _do('points', () => _server.points(b, track, piece));
}
