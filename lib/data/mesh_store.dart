import 'package:sqlite3/sqlite3.dart';

import '../radio/place.dart';
import '../radio/radio_snapshot.dart';
import 'block_store.dart';
import 'message.dart';
import 'plan_store.dart';
import 'rules_store.dart';
import 'sync/backup_choice.dart';
import 'sync/sync_notes.dart';
import 'sync/sync_store.dart';
import 'team_waypoint_store.dart';
import 'together.dart';
import 'track_store.dart';
import 'waypoint_store.dart';

/// Messages, people, waypoints and tracks on this phone, also there without a connection.
class MeshStore {
  MeshStore(String path) : _db = sqlite3.open(path) {
    _setUp();
  }
  MeshStore.inMemory() : _db = sqlite3.openInMemory() {
    _setUp();
  }

  final Database _db;
  late final notes = SyncNotes(_db);
  late final waypoints = WaypointStore(_db, notes);
  late final teamWaypoints = TeamWaypointStore(_db);
  late final tracks = TrackStore(_db, notes);
  late final plans = PlanStore(_db);
  late final blocked = BlockStore(_db);
  late final rules = RulesStore(_db);
  late final sync = SyncStore(_db);

  void _setUp() {
    if (_db.userVersion < 1) {
      _db.execute('''
        BEGIN;
        CREATE TABLE messages (
          id INTEGER PRIMARY KEY,
          packet_id INTEGER NOT NULL,
          talk TEXT NOT NULL,
          sender INTEGER NOT NULL,
          body TEXT NOT NULL,
          time INTEGER NOT NULL,
          delivery TEXT
        );
        CREATE INDEX messages_talk ON messages (talk, id);
        CREATE UNIQUE INDEX messages_once
          ON messages (sender, packet_id) WHERE packet_id <> 0;
        CREATE TABLE peers (
          device INTEGER NOT NULL,
          num INTEGER NOT NULL,
          name TEXT NOT NULL,
          last_heard INTEGER,
          battery INTEGER,
          has_key INTEGER NOT NULL,
          PRIMARY KEY (device, num)
        );
        PRAGMA user_version = 1;
        COMMIT;
      ''');
    }
    if (_db.userVersion < 2) {
      // The last message of a conversation that was on the screen.
      _db.execute('''
        BEGIN;
        CREATE TABLE seen (talk TEXT PRIMARY KEY, message INTEGER NOT NULL);
        INSERT INTO seen SELECT talk, max(id) FROM messages GROUP BY talk;
        PRAGMA user_version = 2;
        COMMIT;
      ''');
    }
    if (_db.userVersion < 3) {
      // The last known place of each person.
      _db.execute('''
        BEGIN;
        ALTER TABLE peers ADD COLUMN lat REAL;
        ALTER TABLE peers ADD COLUMN lon REAL;
        ALTER TABLE peers ADD COLUMN place_time INTEGER;
        ALTER TABLE peers ADD COLUMN place_precision INTEGER;
        PRAGMA user_version = 3;
        COMMIT;
      ''');
    }
    if (_db.userVersion < 4) {
      _db.execute('''
        BEGIN;
        ${WaypointStore.table}
        PRAGMA user_version = 4;
        COMMIT;
      ''');
    }
    if (_db.userVersion < 5) {
      _db.execute('''
        BEGIN;
        ${BlockStore.table}
        PRAGMA user_version = 5;
        COMMIT;
      ''');
    }
    if (_db.userVersion < 6) {
      _db.execute('''
        BEGIN;
        ${RulesStore.table}
        PRAGMA user_version = 6;
        COMMIT;
      ''');
    }
    if (_db.userVersion < 7) {
      _db.execute('''
        BEGIN;
        ALTER TABLE messages ADD COLUMN waypoint INTEGER;
        ${TeamWaypointStore.table}
        PRAGMA user_version = 7;
        COMMIT;
      ''');
    }
    if (_db.userVersion < 8) {
      _db.execute('''
        BEGIN;
        ${TeamWaypointStore.addOwn}
        PRAGMA user_version = 8;
        COMMIT;
      ''');
    }
    _db.execute('BEGIN; ${TrackStore.tables} COMMIT;');
    // After the tables of the tracks, which do not belong to a version.
    if (_db.userVersion < 9) {
      _db.together(() {
        _db.execute(SyncNotes.tables);
        notes.addAll();
        _db.userVersion = 9;
      });
    }
    if (_db.userVersion < 10) {
      _db.execute('''
        BEGIN;
        ${BackupChoiceStore.table}
        PRAGMA user_version = 10;
        COMMIT;
      ''');
    }
    if (_db.userVersion < 11) {
      _db.execute('''
        BEGIN;
        ${PlanStore.tables}
        PRAGMA user_version = 11;
        COMMIT;
      ''');
    }
    // The app was closed while a message was on its way to the device.
    _db.execute(
      "UPDATE messages SET delivery = 'failed' WHERE delivery = 'sending'",
    );
  }

  /// Returns false if we already have it: a device may repeat a message.
  bool addMessage(Message m) {
    _db.execute(
      'INSERT OR IGNORE INTO messages '
      '(packet_id, talk, sender, body, time, delivery, waypoint) '
      'VALUES (?,?,?,?,?,?,?)',
      [
        m.packetId,
        m.talk,
        m.from,
        m.text,
        m.time.millisecondsSinceEpoch,
        m.delivery?.name,
        m.waypoint,
      ],
    );
    if (_db.updatedRows == 0) return false;
    // A changed waypoint has only one message, the newest. The new one is
    // stored first: otherwise it could get the number of the old one, which
    // may count as seen.
    if (m.waypoint case final waypoint?) {
      _db.execute(
        'DELETE FROM messages WHERE talk = ? AND waypoint = ? AND id < ? '
        'AND (delivery IS NULL) = ?',
        [m.talk, waypoint, _db.lastInsertRowId, m.isMine ? 0 : 1],
      );
    }
    return true;
  }

  /// The newest messages of a conversation, oldest first. Those of blocked
  /// people stay in the database, but nothing here gives them out.
  List<Message> messages(String talk, {int limit = 200}) => [
    for (final r in _db.select(
      'SELECT * FROM messages WHERE talk = ? AND ${BlockStore.notBlocked} '
      'ORDER BY id DESC LIMIT ?',
      [talk, limit],
    ))
      _message(r),
  ].reversed.toList();

  /// Received messages nobody has looked at yet, oldest first.
  List<Message> unseen(String talk) => [
    for (final r in _db.select(
      'SELECT * FROM messages WHERE talk = ?1 AND delivery IS NULL AND id > '
      'coalesce((SELECT message FROM seen WHERE talk = ?1), 0) '
      'AND ${BlockStore.notBlocked} ORDER BY id',
      [talk],
    ))
      _message(r),
  ];

  /// How many there are in each conversation, only those with new ones.
  Map<String, int> unseenCounts() => {
    for (final r in _db.select(
      'SELECT m.talk, count(*) AS n FROM messages m '
      'LEFT JOIN seen s ON s.talk = m.talk '
      'WHERE m.delivery IS NULL AND m.id > coalesce(s.message, 0) '
      'AND ${BlockStore.notBlocked} '
      'GROUP BY m.talk',
    ))
      r['talk'] as String: r['n'] as int,
  };

  /// The conversations with a new message from [num], also of other teams and
  /// other own devices.
  List<String> newTalksOf(int num) => [
    for (final r in _db.select(
      'SELECT DISTINCT m.talk FROM messages m '
      'LEFT JOIN seen s ON s.talk = m.talk '
      'WHERE m.sender = ? AND m.delivery IS NULL '
      'AND m.id > coalesce(s.message, 0)',
      [num],
    ))
      r['talk'] as String,
  ];

  void markSeen(String talk) => _db.execute(
    'INSERT OR REPLACE INTO seen '
    'SELECT talk, max(id) FROM messages WHERE talk = ? GROUP BY talk',
    [talk],
  );

  Message? sentMessage(int from, int packetId) {
    final r = _db.select(
      'SELECT * FROM messages '
      'WHERE sender = ? AND packet_id = ? AND delivery IS NOT NULL',
      [from, packetId],
    );
    return r.isEmpty ? null : _message(r.first);
  }

  /// Our messages that brought a waypoint to [talk], by its number.
  Map<int, Message> sentWaypoints(String talk) => {
    for (final r in _db.select(
      'SELECT * FROM messages WHERE talk = ? AND waypoint IS NOT NULL '
      'AND delivery IS NOT NULL ORDER BY id',
      [talk],
    ))
      r['waypoint'] as int: _message(r),
  };

  void setDelivery(int id, Delivery d) => _db.execute(
    'UPDATE messages SET delivery = ? WHERE id = ?',
    [d.name, id],
  );

  void delete(int id) => _db.execute('DELETE FROM messages WHERE id = ?', [id]);

  static Message _message(Row r) => Message(
    id: r['id'] as int,
    packetId: r['packet_id'] as int,
    talk: r['talk'] as String,
    from: r['sender'] as int,
    text: r['body'] as String,
    time: DateTime.fromMillisecondsSinceEpoch(r['time'] as int),
    waypoint: r['waypoint'] as int?,
    delivery: r['delivery'] == null
        ? null
        : Delivery.values.byName(r['delivery'] as String),
  );

  /// Everybody with a conversation with [device].
  Set<int> partners(int device) => {
    for (final r in _db.select(
      'SELECT DISTINCT talk FROM messages WHERE talk GLOB ?',
      ['p:$device:*'],
    ))
      ?Talk.peerOf(r['talk'] as String),
  };

  /// Replaces what [device] knows about the others. People it forgot stay
  /// if there are messages, but without a key. The device forgets places and
  /// times too, for example when it restarts. The last ones we know stay.
  void savePeers(int device, Iterable<Peer> peers) {
    final known = this.peers(device);
    _db.execute('BEGIN');
    try {
      _db.execute(
        'DELETE FROM peers WHERE device = ?1 AND NOT EXISTS (SELECT 1 '
        "FROM messages WHERE talk = 'p:' || ?1 || ':' || peers.num)",
        [device],
      );
      _db.execute('UPDATE peers SET has_key = 0 WHERE device = ?', [device]);
      for (final p in peers) {
        savePeer(device, p.after(known[p.num]));
      }
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  void savePeer(int device, Peer p) =>
      _db.execute('INSERT OR REPLACE INTO peers VALUES (?,?,?,?,?,?,?,?,?,?)', [
        device,
        p.num,
        p.name,
        p.lastHeard?.millisecondsSinceEpoch,
        p.battery,
        p.hasKey ? 1 : 0,
        p.place?.lat,
        p.place?.lon,
        p.place?.time?.millisecondsSinceEpoch,
        p.place?.precision,
      ]);

  Map<int, Peer> peers(int device) => {
    for (final r in _db.select('SELECT * FROM peers WHERE device = ?', [
      device,
    ]))
      r['num'] as int: Peer(
        r['num'] as int,
        name: r['name'] as String,
        lastHeard: _time(r['last_heard']),
        battery: r['battery'] as int?,
        hasKey: r['has_key'] == 1,
        place: r['lat'] == null
            ? null
            : Place(
                r['lat'] as double,
                r['lon'] as double,
                time: _time(r['place_time']),
                precision: r['place_precision'] as int?,
              ),
      ),
  };

  static DateTime? _time(Object? ms) =>
      ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms as int);

  void close() => _db.close();
}
