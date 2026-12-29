import 'dart:async';

import 'package:flutter/services.dart';
import 'package:maplibre/maplibre.dart' show Geographic, UserLocation;
import 'package:material_ui/material_ui.dart';

/// Where the phone is, only while somebody looks at the map. The value is null
/// as long as that is not known. The user was asked before, nothing here asks.
class OwnPlace extends ValueNotifier<UserLocation?> {
  OwnPlace() : super(null) {
    _life = AppLifecycleListener(
      onHide: _check,
      onShow: _check,
      onResume: _check,
    );
  }

  /// The channel serves one listener only, and there can be two maps on top
  /// of each other. So all of them share this stream.
  static final _phone = const EventChannel('mesh/place')
      .receiveBroadcastStream();

  /// What the others were told last, for a map that opens later.
  static Object? _last;
  static final _lastAge = Stopwatch();
  static int _listeners = 0;

  late final AppLifecycleListener _life;
  StreamSubscription<Object?>? _listening;
  bool _wanted = false;
  Timer? _tooOld;

  set wanted(bool v) {
    _wanted = v;
    _check();
  }

  /// Somebody can see the app.
  static bool get appIsOpen => switch (WidgetsBinding.instance.lifecycleState) {
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => false,
    _ => true,
  };

  void _check() {
    if (!_wanted || !appIsOpen) return _stop();
    if (_listening != null) return;
    if (_listeners++ == 0) _last = null;
    _listening = _phone.listen(_onEvent, onError: (Object _) => _onEvent(null));
    if (_last != null) _take(_last, _lastAge.elapsed);
  }

  /// Null: location is switched off.
  void _onEvent(Object? e) {
    _last = e;
    _lastAge
      ..reset()
      ..start();
    _take(e, Duration.zero);
  }

  void _take(Object? e, Duration age) {
    _tooOld?.cancel();
    if (e case [final double lat, final double lon, final double accuracy]) {
      value = UserLocation(
        position: Geographic(lon: lon, lat: lat),
        accuracy: accuracy,
      );
      // No news, for example in a tunnel: nobody knows any more. Phones send a
      // rough place only a few times an hour.
      final good = accuracy > 1000
          ? const Duration(minutes: 30)
          : const Duration(minutes: 1);
      _tooOld = Timer(good - age, () => value = _last = null);
    } else {
      value = null;
    }
  }

  /// A place from before is not kept: the phone may be somewhere else.
  void _stop() {
    _leave();
    value = null;
  }

  void _leave() {
    _tooOld?.cancel();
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
    super.dispose();
  }
}
