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

  static const _phone = EventChannel('mesh/place');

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
    _listening ??= _phone.receiveBroadcastStream().listen(
      _onEvent,
      onError: (Object _) => _onEvent(null),
    );
  }

  /// Null: location is switched off.
  void _onEvent(Object? e) {
    _tooOld?.cancel();
    if (e case [final double lat, final double lon, final double accuracy]) {
      value = UserLocation(
        position: Geographic(lon: lon, lat: lat),
        accuracy: accuracy,
      );
      // No news, for example in a tunnel: nobody knows any more. Phones send a
      // rough place only a few times an hour.
      _tooOld = Timer(
        accuracy > 1000
            ? const Duration(minutes: 30)
            : const Duration(minutes: 1),
        () => value = null,
      );
    } else {
      value = null;
    }
  }

  /// A place from before is not kept: the phone may be somewhere else.
  void _stop() {
    unawaited(_listening?.cancel());
    _listening = null;
    _tooOld?.cancel();
    value = null;
  }

  @override
  void dispose() {
    _wanted = false;
    _tooOld?.cancel();
    unawaited(_listening?.cancel());
    _life.dispose();
    super.dispose();
  }
}
