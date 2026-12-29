import 'package:sqlite3/sqlite3.dart';

import '../map/geo.dart';
import 'track_line.dart';

/// One recording, or a measurement of the battery without positions.
class Run {
  const Run(this.id, this.started, this.ended, this.every);
  final int id;
  final DateTime started;

  /// Null: still open, or interrupted.
  final DateTime? ended;

  /// Seconds between two positions. 0: no positions.
  final int every;
}

/// Something that happened, with the battery at that moment.
class TrackEvent {
  const TrackEvent(this.time, this.what, this.phone);
  final DateTime time;
  final String what;
  final Map<String, Object?> phone;
  int? get level => phone['level'] as int?;

  /// In thousandths of a milliampere hour.
  int? get charge => phone['charge'] as int?;
  bool get charging => phone['charging'] == 1;
}

/// The test has its own file. The database of the app stays as it is, so the
/// next version of the app can still read it.
///
/// Every row is on the disk before the next one comes.
class TrackLog {
  TrackLog(String path) : _db = sqlite3.open(path) {
    _setUp();
  }
  TrackLog.inMemory() : _db = sqlite3.openInMemory() {
    _setUp();
  }
  final Database _db;

  void _setUp() => _db.execute('''
    CREATE TABLE IF NOT EXISTS runs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      started INTEGER NOT NULL, ended INTEGER, every INTEGER NOT NULL
    );
    CREATE TABLE IF NOT EXISTS fixes (
      id INTEGER PRIMARY KEY, run INTEGER NOT NULL,
      time INTEGER NOT NULL, saved INTEGER NOT NULL,
      lat REAL NOT NULL, lon REAL NOT NULL, accuracy REAL NOT NULL,
      height REAL, speed REAL, used TEXT NOT NULL
    );
    CREATE INDEX IF NOT EXISTS fixes_run ON fixes (run, id);
    CREATE TABLE IF NOT EXISTS events (
      id INTEGER PRIMARY KEY, run INTEGER NOT NULL,
      time INTEGER NOT NULL, what TEXT NOT NULL,
      level INTEGER, charge INTEGER, charging INTEGER,
      saver INTEGER, saverLocation INTEGER, screen INTEGER
    );
    CREATE INDEX IF NOT EXISTS events_run ON events (run, id);
  ''');

  static DateTime _time(Object? ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms! as int);

  /// The newest first.
  List<Run> runs() => [
    for (final r in _db.select('SELECT * FROM runs ORDER BY id DESC'))
      Run(
        r['id'] as int,
        _time(r['started']),
        r['ended'] == null ? null : _time(r['ended']),
        r['every'] as int,
      ),
  ];

  int begin(DateTime at, int every) {
    _db.execute('INSERT INTO runs (started, every) VALUES (?, ?)', [
      at.millisecondsSinceEpoch,
      every,
    ]);
    return _db.lastInsertRowId;
  }

  void end(int run, DateTime at) => _db.execute(
    'UPDATE runs SET ended = ? WHERE id = ?',
    [at.millisecondsSinceEpoch, run],
  );

  void addFix(int run, Fix f, FixUse used, DateTime saved) => _db.execute(
    'INSERT INTO fixes '
    '(run, time, saved, lat, lon, accuracy, height, speed, used) '
    'VALUES (?,?,?,?,?,?,?,?,?)',
    [
      run,
      f.time.millisecondsSinceEpoch,
      saved.millisecondsSinceEpoch,
      f.at.lat,
      f.at.lon,
      f.at.accuracy,
      f.height,
      f.speed,
      used.name,
    ],
  );

  void addEvent(int run, DateTime at, String what, Map<String, Object?> phone) {
    int? flag(Object? v) => v is bool ? (v ? 1 : 0) : v as int?;
    _db.execute(
      'INSERT INTO events (run, time, what, level, charge, charging, saver, '
      'saverLocation, screen) VALUES (?,?,?,?,?,?,?,?,?)',
      [
        run,
        at.millisecondsSinceEpoch,
        what,
        for (final k in const [
          'level',
          'charge',
          'charging',
          'saver',
          'saverLocation',
          'screen',
        ])
          flag(phone[k]),
      ],
    );
  }

  /// With the time each one was saved.
  List<(Fix, DateTime, FixUse)> fixes(int run) => [
    for (final r in _db.select(
      'SELECT * FROM fixes WHERE run = ? ORDER BY id',
      [run],
    ))
      (
        Fix(
          _time(r['time']),
          Spot(
            r['lat'] as double,
            r['lon'] as double,
            accuracy: r['accuracy'] as double,
          ),
          height: r['height'] as double?,
          speed: r['speed'] as double?,
        ),
        _time(r['saved']),
        FixUse.values.byName(r['used'] as String),
      ),
  ];

  List<TrackEvent> events(int run) => [
    for (final r in _db.select(
      'SELECT * FROM events WHERE run = ? ORDER BY id',
      [run],
    ))
      TrackEvent(_time(r['time']), r['what'] as String, {...r}),
  ];

  /// The line once more from the saved positions, also after a restart.
  TrackLine line(int run) {
    final line = TrackLine();
    final cuts = [
      for (final e in events(run))
        if (e.what == 'continue') e.time,
    ];
    for (final (f, saved, _) in fixes(run)) {
      while (cuts.isNotEmpty && !cuts.first.isAfter(saved)) {
        cuts.removeAt(0);
        line.cut();
      }
      line.add(f);
    }
    if (cuts.isNotEmpty) line.cut();
    return line;
  }

  /// Everything in one file, to look at on a computer.
  void copyTo(String path) => _db.execute('VACUUM INTO ?', [path]);

  void deleteAll() => _db.execute(
    'BEGIN; DELETE FROM fixes; DELETE FROM events; DELETE FROM runs; COMMIT;',
  );

  void close() => _db.close();
}
