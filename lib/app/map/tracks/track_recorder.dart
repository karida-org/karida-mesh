import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../data/track.dart';
import '../../../data/track_store.dart';
import '../../../log/app_log.dart';
import 'track_line.dart';
import 'track_phone.dart';
import 'track_shape.dart';
import 'track_text.dart';

/// [interrupted]: the app was closed in the middle of a recording.
enum TrackState { idle, recording, paused, interrupted }

/// Whether positions arrive. [off]: location is switched off.
enum TrackSignal { good, searching, off }

/// What came out of a recording. Without a [track], no position was found.
class TrackEnd {
  const TrackEnd(this.track);
  final int? track;
}

/// Records the own way. Belongs to the app and not to a screen, so it goes on
/// with the screen off. Every position is on the disk before the next one
/// comes.
class TrackRecorder extends ChangeNotifier {
  TrackRecorder(this._store, this._log, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const every = Duration(seconds: 5);
  static const _minute = Duration(minutes: 1);

  final TrackStore _store;
  final AppLog _log;
  final DateTime Function() _clock;
  final _phone = TrackPhone();

  TrackState _state = TrackState.idle;
  TrackState get state => _state;

  /// The last recording that was finished, until a page has shown it.
  final ended = ValueNotifier<TrackEnd?>(null);

  int? _id;
  TrackLine _line = TrackLine();
  double get metres => _line.metres;

  /// Null while there is no recording.
  TrackShape? get shape => _id == null ? null : _line.shape;

  /// The recorded time until the last pause, and since when it runs again.
  Duration _before = Duration.zero;
  DateTime? _since;
  Duration get time => _before + _running(_clock());

  Duration _running(DateTime now) {
    final since = _since;
    // Somebody can set the clock back.
    if (since == null || now.isBefore(since)) return Duration.zero;
    return now.difference(since);
  }

  /// When the recording was certainly running for the last time.
  DateTime? get seen => _seen;
  DateTime? _seen;

  bool _off = false;
  TrackSignal get signal {
    if (_off) return TrackSignal.off;
    final good = _line.lastGood, since = _since;
    // A position from before the pause says nothing about now.
    if (good == null || since == null || good.isBefore(since)) {
      return TrackSignal.searching;
    }
    return _clock().difference(good) > _minute
        ? TrackSignal.searching
        : TrackSignal.good;
  }

  /// Positions the phone could not store. They are tried again.
  final _waiting = <TrackPoint>[];
  bool _full = false;
  bool get full => _full;

  /// The permanent notification is there.
  bool _served = false;
  Timer? _tick;
  bool _disposed = false;

  /// Looks whether a recording was open when the app was closed.
  Future<void> begin() async {
    _phone.listen(onFix: _onFix, onAction: _onAction);
    final open = _store.open();
    if (open == null) return;
    _id = open.id;
    _line = TrackLine.from(TrackShape.of(_store.points(open.id)), open.metres);
    _before = open.time;
    _seen = open.seen;
    _state = open.paused ? TrackState.paused : TrackState.interrupted;
    _log.add('track', {'what': _state.name});
    notifyListeners();
    if (!open.paused) unawaited(_remindLater());
  }

  /// Nobody opened the app, the phone started it again.
  Future<void> _remindLater() async {
    await Future<void>.delayed(const Duration(seconds: 5));
    if (_state == TrackState.interrupted &&
        !_disposed &&
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      await _phone.remind(on: true);
    }
  }

  /// One after the other: a tap in the notification can come while another
  /// one is still at work.
  Future<void>? _busy;
  Future<T> _inTurn<T>(Future<T> Function() work) async {
    while (_busy != null) {
      await _busy;
    }
    final done = Completer<void>();
    _busy = done.future;
    try {
      return await work();
    } finally {
      _busy = null;
      done.complete();
    }
  }

  /// Null if it worked.
  Future<TrackProblem?> start() => _inTurn(() async {
    if (_state != TrackState.idle) return null;
    _off = false;
    final refused = await _open();
    if (refused != null) return refused;
    try {
      _id = _store.begin(_clock());
    } on SqliteException {
      await _close();
      return TrackProblem.storage;
    }
    _line = TrackLine();
    _before = Duration.zero;
    _waiting.clear();
    _full = false;
    await _run('start');
    return null;
  });

  /// After a pause or an interruption. Null if it worked.
  Future<TrackProblem?> resume() => _inTurn(() async {
    if (_state != TrackState.paused && _state != TrackState.interrupted) {
      return null;
    }
    _off = false;
    final refused = await _open();
    if (refused != null) return refused;
    _line.cut();
    await _run('continue');
    return null;
  });

  Future<TrackProblem?> _open() async {
    final served = _served;
    var refused = served
        ? null
        : await _phone.begin(trackLine(phoneTexts, time, metres));
    if (refused != null) return refused;
    _served = true;
    refused = await _phone.positions(every);
    // After a pause the notification stays, for the next try.
    if (refused != null && !served) await _close();
    return refused;
  }

  Future<void> _close() async {
    _served = false;
    await _phone.end();
  }

  Future<void> _run(String what) async {
    _since = _clock();
    _state = TrackState.recording;
    _save();
    _log.add('track', {'what': what});
    _tick ??= Timer.periodic(_minute, (_) => _alive());
    notifyListeners();
    await _show();
  }

  Future<void> pause() => _inTurn(() async {
    if (_state != TrackState.recording) return;
    _stopClock();
    _state = TrackState.paused;
    _save();
    _log.add('track', {'what': 'pause'});
    notifyListeners();
    await _phone.noPositions();
    await _show();
  });

  void _stopClock() {
    _before = time;
    _since = null;
    _tick?.cancel();
    _tick = null;
  }

  /// False if the phone could not store the end. Then nothing has changed.
  Future<bool> finish() => _inTurn(() async {
    final id = _id;
    if (id == null) return true;
    // After an interruption, nothing was recorded until now.
    final at = switch (_state) {
      TrackState.interrupted => _seen!,
      _ => _clock(),
    };
    final empty = _line.isEmpty;
    try {
      empty ? _store.delete(id) : _write(at, ended: at);
    } on SqliteException {
      _full = true;
      notifyListeners();
      return false;
    }
    _stopClock();
    _state = TrackState.idle;
    _id = null;
    _log.add('track', {'what': 'finish'});
    ended.value = TrackEnd(empty ? null : id);
    notifyListeners();
    await _close();
    return true;
  });

  void _write(DateTime now, {DateTime? ended}) {
    _store.save(
      _id!,
      points: _waiting,
      metres: _line.metres,
      time: time,
      seen: now,
      paused: _state == TrackState.paused,
      ended: ended,
    );
    _waiting.clear();
    _seen = now;
    _full = false;
  }

  void _save() {
    try {
      _write(_clock());
    } on SqliteException {
      // The phone is full. The positions wait for the next try.
      _full = true;
    }
  }

  void _alive() {
    _save();
    unawaited(_show());
    notifyListeners();
  }

  /// The notification says it too when nothing is recorded: the phone is
  /// often in a pocket.
  Future<void> _show() {
    final t = phoneTexts;
    final text = switch (_state) {
      _ when _full => t.trackFull,
      TrackState.recording when _off => t.trackOffShort,
      _ => trackLine(t, time, metres),
    };
    return _phone.show(text, paused: _state == TrackState.paused);
  }

  void _onAction(String action) {
    switch (action) {
      case 'pause':
        unawaited(pause());
      case 'continue':
        unawaited(resume());
      case 'finish':
        unawaited(finish());
      case 'refused':
        _log.add('track', {'what': 'refused'});
        _served = false;
        unawaited(pause());
      case 'off' || 'on':
        _off = action == 'off';
        if (_state != TrackState.recording) return;
        notifyListeners();
        unawaited(_show());
    }
  }

  void _onFix(Fix f) {
    // One that was on its way when the user pressed "Pause", or one the phone
    // still knew from before the start.
    if (_state != TrackState.recording || f.time.isBefore(_since!)) return;
    final trouble = _off || _full;
    _off = false;
    final kept = _line.add(f) == FixUse.kept;
    if (kept) {
      _waiting.add(
        TrackPoint(
          part: _line.part,
          time: f.time,
          lat: f.at.lat,
          lon: f.at.lon,
          accuracy: f.at.accuracy,
          height: f.height,
          seaHeight: f.seaHeight,
        ),
      );
    }
    // The timer can sleep together with the phone, positions wake it up.
    if (kept || _clock().difference(_seen!) >= _minute) _save();
    if (trouble != _full) unawaited(_show());
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _tick?.cancel();
    _phone.stopListening();
    ended.dispose();
    super.dispose();
  }
}
