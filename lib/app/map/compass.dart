import 'dart:async';

import 'package:flutter/services.dart';
import 'package:maplibre/maplibre.dart' show UserHeading;
import 'package:material_ui/material_ui.dart';

import 'own_place.dart';

/// What the compass of the phone is good for at this moment.
enum CompassState {
  /// Nothing heard from it yet, or nobody listens.
  waiting,
  good,

  /// Too far off, for example next to a magnet.
  bad,

  /// This phone has none.
  missing,
}

/// Where the phone points, only while somebody looks at the map.
class Compass extends ValueNotifier<CompassState> {
  Compass() : super(CompassState.waiting) {
    _life = AppLifecycleListener(
      onHide: _check,
      onShow: _check,
      onResume: _check,
    );
  }

  /// Shared for the same reason as the stream of [OwnPlace].
  static final _phone = const EventChannel('mesh/compass')
      .receiveBroadcastStream();

  /// What the others were told last. A phone that lies still says nothing.
  static Object? _last;
  static int _listeners = 0;

  /// In degrees: from [_tooBad] on nobody should rely on it. After that it has
  /// to be better than [_goodAgain], so that it does not change all the time.
  static const _tooBad = 45.0, _goodAgain = 35.0;

  /// It has to be bad for a while. Many phones begin like that.
  static const _patience = Duration(seconds: 2);

  /// After that a compass that says nothing at all counts as a bad one.
  static const _silence = Duration(seconds: 10);

  /// Smaller turns are not worth drawing the map again.
  static const _step = 2.0;

  /// It can be used, but the direction is only a rough one.
  final rough = ValueNotifier(false);
  static const _roughFrom = 30.0, _exactFrom = 25.0;

  late final AppLifecycleListener _life;
  StreamSubscription<Object?>? _listening;
  Timer? _badSince, _silent;
  bool _wanted = false;

  final _news = StreamController<UserHeading>.broadcast();
  UserHeading? _heading;

  /// Begins with the last direction. Only of use while the value is
  /// [CompassState.good].
  late final Stream<UserHeading> headings = Stream.multi((to) {
    if (_heading case final h?) to.add(h);
    final news = _news.stream.listen(to.add);
    to.onCancel = news.cancel;
  });

  set wanted(bool v) {
    _wanted = v;
    _check();
  }

  void _check() {
    if (!_wanted || !OwnPlace.appIsOpen) return _stop();
    if (_listening != null) return;
    if (_listeners++ == 0) _last = null;
    _silent = Timer(_silence, () => value = CompassState.bad);
    // Without a compass in the app, for example in tests, it is missing too.
    _listening = _phone.listen(
      _onEvent,
      onError: (Object _) => _onEvent('missing'),
    );
    if (_last case final last?) _take(last);
  }

  void _onEvent(Object? e) {
    _last = e;
    _take(e);
  }

  void _take(Object? e) {
    _silent?.cancel();
    if (e case [final double degrees, final double error]) {
      if (error >= (value == CompassState.bad ? _goodAgain : _tooBad)) {
        // The last direction stays until it is certain.
        _badSince ??= Timer(_patience, () => value = CompassState.bad);
        return;
      }
      _badSince?.cancel();
      _badSince = null;
      final old = _heading;
      if (old == null ||
          turn(old.heading, degrees).abs() >= _step ||
          (error - old.accuracy!).abs() >= 10) {
        _news.add(_heading = UserHeading(heading: degrees, accuracy: error));
        rough.value = error >= (rough.value ? _exactFrom : _roughFrom);
      }
      value = CompassState.good;
    } else {
      _forget();
      value = CompassState.missing;
    }
  }

  void _forget() {
    _silent?.cancel();
    _badSince?.cancel();
    _badSince = null;
    _heading = null;
  }

  void _stop() {
    _leave();
    value = CompassState.waiting;
  }

  void _leave() {
    _forget();
    if (_listening == null) return;
    _listeners--;
    unawaited(_listening?.cancel());
    _listening = null;
  }

  @override
  void dispose() {
    _wanted = false;
    _leave();
    _life.dispose();
    unawaited(_news.close());
    rough.dispose();
    super.dispose();
  }
}

/// How far it is from one direction to the other, the shorter way round: from
/// -180 to 180, to the right above 0.
double turn(double from, double to) => (to - from + 180) % 360 - 180;
