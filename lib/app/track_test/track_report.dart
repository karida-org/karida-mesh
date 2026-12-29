import 'track_line.dart';
import 'track_log.dart';

/// The numbers the test is about.
class TrackReport {
  /// [running]: it goes on at this moment.
  TrackReport(TrackLog log, this.run, DateTime now, {bool running = false}) {
    final events = log.events(run.id);
    final fixes = log.fixes(run.id);
    // After an interruption the last sign of life counts.
    until =
        run.ended ??
        (running
            ? now
            : lastSign(run, events, fixes.isEmpty ? null : fixes.last.$2));
    metres = log.line(run.id).metres;
    this.fixes = fixes.length;
    for (final (_, _, used) in fixes) {
      uses[used] = (uses[used] ?? 0) + 1;
    }
    points = uses[FixUse.kept] ?? 0;

    // Nothing is expected during a pause or while the app was closed.
    var listening = false;
    DateTime? from;
    var i = 0;
    TrackEvent? first, before;
    void quiet(DateTime to) {
      if (!listening || from == null) return;
      final d = to.difference(from);
      if (d > longestSilence) longestSilence = d;
    }

    for (final e in events) {
      for (; i < fixes.length && !fixes[i].$2.isAfter(e.time); i++) {
        quiet(fixes[i].$1.time);
        from = fixes[i].$1.time;
      }
      switch (e.what) {
        case 'start' || 'continue':
          listening = true;
          from = e.time;
          first = before = e;
        case 'pause' || 'finish':
          quiet(e.time);
          listening = false;
          _use(first, e);
          first = null;
        case 'interrupted':
          interruptions++;
          // Until the last sign of life. What came later was not measured.
          if (before case final b?) quiet(b.time);
          listening = false;
          _use(first, before);
          first = null;
        default:
          if (first != null) before = e;
      }
      if (first != null && e.charging) wasCharging = true;
    }
    _use(first, before);
    for (; i < fixes.length; i++) {
      quiet(fixes[i].$1.time);
      from = fixes[i].$1.time;
    }
    if (running || run.ended != null) quiet(until);
    for (final (f, saved, _) in fixes) {
      final late = saved.difference(f.time);
      if (late > longestDelay) longestDelay = late;
    }
    for (var n = 1; n < fixes.length; n++) {
      final (x, y) = (fixes[n - 1].$1.at, fixes[n].$1.at);
      if (x.lat == y.lat && x.lon == y.lon) repeated++;
    }
  }

  /// Adds the battery of one stretch without a pause or an interruption.
  void _use(TrackEvent? a, TrackEvent? b) {
    if (a == null || b == null || identical(a, b)) return;
    if (a.level == null || b.level == null) return;
    measured += b.time.difference(a.time);
    percent = (percent ?? 0) + a.level! - b.level!;
    if (a.charge != null && b.charge != null) {
      milliampHours = (milliampHours ?? 0) + (a.charge! - b.charge!) / 1000;
    }
  }

  double? _perHour(num? used) => used == null || measured.inSeconds == 0
      ? null
      : used * 3600 / measured.inSeconds;
  double? get percentPerHour => _perHour(percent);
  double? get milliampHoursPerHour => _perHour(milliampHours);

  /// The time the battery numbers are about, without pauses.
  Duration measured = Duration.zero;

  /// The same place as before, to the last digit: maybe not a new one.
  int repeated = 0;

  final Run run;
  late final DateTime until;
  late final double metres;
  late final int fixes, points;
  final uses = <FixUse, int>{};
  Duration longestSilence = Duration.zero, longestDelay = Duration.zero;
  int interruptions = 0;
  bool wasCharging = false;
  int? percent;
  double? milliampHours;

  /// When the app was still running for sure.
  static DateTime lastSign(Run run, List<TrackEvent> events, DateTime? saved) {
    var at = run.started;
    for (final e in events) {
      if (e.what == 'interrupted' || e.what.startsWith('app was')) continue;
      if (e.time.isAfter(at)) at = e.time;
    }
    return saved != null && saved.isAfter(at) ? saved : at;
  }

  static String _span(Duration d) => d.inMinutes >= 60
      ? '${d.inHours} h ${d.inMinutes % 60} min'
      : d.inMinutes > 0
      ? '${d.inMinutes} min ${d.inSeconds % 60} s'
      : '${d.inSeconds} s';

  /// Plain English, only for this test.
  List<(String, String)> get rows => [
    ('Time', _span(until.difference(run.started))),
    if (percent != null) ...[
      ('Battery measured for', _span(measured)),
      (
        'Battery',
        '$percent %${percentPerHour == null ? '' : ', ${percentPerHour!.toStringAsFixed(1)} % per hour'}',
      ),
    ],
    if (milliampHoursPerHour != null)
      (
        'Battery, exact',
        '${milliampHours!.round()} mAh, ${milliampHoursPerHour!.round()} mAh per hour',
      ),
    if (wasCharging)
      ('Charged meanwhile', 'Yes, the battery numbers are wrong'),
    if (run.every > 0) ...[
      ('Distance', '${(metres / 1000).toStringAsFixed(2)} km'),
      ('Positions', '$fixes'),
      (
        'Used for the line',
        '$points, not used: ${uses[FixUse.still] ?? 0} standing still, '
            '${uses[FixUse.poor] ?? 0} poor, ${uses[FixUse.jump] ?? 0} jumps',
      ),
      ('Exactly the same place again', '$repeated'),
      ('Longest time without a position', _span(longestSilence)),
      ('Longest delay until saved', _span(longestDelay)),
    ],
    ('Interruptions', '$interruptions'),
  ];
}
