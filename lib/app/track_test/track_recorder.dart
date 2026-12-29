import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../map/geo.dart';
import 'track_line.dart';
import 'track_log.dart';
import 'track_report.dart';

enum TrackState { idle, recording, paused, interrupted }

/// TEST, Android only. Runs without a screen, together with the service.
class TrackRecorder extends ChangeNotifier {
  TrackRecorder(this.log, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  /// Null on phones without this test.
  static TrackRecorder? instance;

  final TrackLog log;
  final DateTime Function() _clock;
  static const _phone = MethodChannel('mesh/track');

  TrackState state = TrackState.idle;
  Run? run;
  TrackLine line = TrackLine();
  Fix? last;
  FixUse? lastUse;

  /// Why something did not work, for the test page.
  String? problem;
  Timer? _minute;

  /// Looks whether a recording was open when the app was closed.
  Future<void> begin() async {
    _phone.setMethodCallHandler(_onPhone);
    final open = log.runs().where((r) => r.ended == null).firstOrNull;
    if (open == null) return;
    run = open;
    line = log.line(open.id);
    state = TrackState.interrupted;
    notifyListeners();
    await _note('interrupted');
    await _note('app was closed, ${await _ask<String>('lastExit')}');
    // Nobody opened the app, Android started it again.
    await Future<void>.delayed(const Duration(seconds: 5));
    if (state == TrackState.interrupted && !_visible) {
      await _ask<void>('interrupted', true);
    }
  }

  /// After the page deleted something.
  void changed() => notifyListeners();

  static bool get _visible =>
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  Future<void> start(int every) async {
    if (state != TrackState.idle || _busy) return;
    // A second tap must not begin a second one.
    _busy = true;
    try {
      await _start(every);
    } finally {
      _busy = false;
    }
  }

  bool _busy = false;

  Future<void> _start(int every) async {
    problem = await _ask<String>('begin', 'Recording your track (test)');
    if (problem != null) return notifyListeners();
    run = Run(log.begin(_clock(), every), _clock(), null, every);
    line = TrackLine();
    last = null;
    lastUse = null;
    await _listen('start');
  }

  Future<void> resume() async {
    if (state == TrackState.interrupted) {
      problem = await _ask<String>('begin', 'Recording your track (test)');
      if (problem != null) return notifyListeners();
      await _ask<void>('interrupted', false);
    } else if (state != TrackState.paused) {
      return;
    }
    line.cut();
    await _listen('continue');
  }

  Future<void> _listen(String what) async {
    state = TrackState.recording;
    await _note(what);
    if (run!.every > 0) {
      problem = await _ask<String>('listen', run!.every * 1000);
    }
    if (problem != null) await _note('refused: $problem');
    _minute ??= Timer.periodic(const Duration(minutes: 1), (_) => _alive());
    await _show();
    notifyListeners();
  }

  Future<void> pause() async {
    if (state != TrackState.recording) return;
    state = TrackState.paused;
    await _ask<void>('silent');
    await _note('pause');
    await _show();
    notifyListeners();
  }

  Future<void> finish() async {
    final r = run;
    if (r == null) return;
    // After an interruption the time until now does not count.
    final at = state == TrackState.interrupted ? _lastSign(r) : _clock();
    if (state != TrackState.interrupted) await _note('finish');
    state = TrackState.idle;
    run = null;
    _minute?.cancel();
    _minute = null;
    log.end(r.id, at);
    await _ask<void>('end');
    await _ask<void>('interrupted', false);
    notifyListeners();
  }

  DateTime _lastSign(Run r) =>
      TrackReport.lastSign(r, log.events(r.id), log.fixes(r.id).lastOrNull?.$2);

  Future<void> _alive() async {
    await _note('alive');
    await _show();
    notifyListeners();
  }

  Future<void> _note(String what) async {
    final r = run;
    if (r == null) return;
    final phone = await _ask<Map<Object?, Object?>>('state');
    log.addEvent(r.id, _clock(), what, {
      for (final MapEntry(:key, :value) in (phone ?? const {}).entries)
        '$key': value,
    });
  }

  Future<void> _show() async {
    final r = run;
    if (r == null) return;
    final d = _clock().difference(r.started);
    final time = '${d.inHours}:${'${d.inMinutes % 60}'.padLeft(2, '0')}';
    final way = r.every == 0
        ? 'only the battery'
        : '${(line.metres / 1000).toStringAsFixed(1)} km';
    await _ask<void>('show', {
      'text':
          '${state == TrackState.paused ? 'Paused' : 'Recording your track'}'
          ' (test), $time, $way',
      'paused': state == TrackState.paused,
    });
  }

  Future<void> _onPhone(MethodCall call) async {
    switch (call.method) {
      case 'fix':
        _onFix(call.arguments as List<Object?>);
      case 'action':
        switch (call.arguments as String) {
          case 'pause':
            await pause();
          case 'continue':
            await resume();
          case 'finish':
            await finish();
          case final other:
            await _note(other);
        }
    }
  }

  void _onFix(List<Object?> v) {
    // One that was on its way when the user pressed "Pause".
    if (state != TrackState.recording) return;
    final f = Fix(
      DateTime.fromMillisecondsSinceEpoch(v[0]! as int),
      Spot(v[1]! as double, v[2]! as double, accuracy: v[3]! as double),
      height: v[4] as double?,
      speed: v[5] as double?,
    );
    final used = line.add(f);
    log.addFix(run!.id, f, used, _clock());
    last = f;
    lastUse = used;
    notifyListeners();
  }

  Future<T?> _ask<T>(String what, [Object? arguments]) async {
    try {
      return await _phone.invokeMethod<T>(what, arguments);
    } on MissingPluginException {
      return null;
    }
  }

  @override
  void dispose() {
    _minute?.cancel();
    super.dispose();
  }
}
