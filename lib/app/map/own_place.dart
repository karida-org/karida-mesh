import 'dart:async';

import 'package:flutter/services.dart';
import 'package:maplibre/maplibre.dart' show Geographic, UserLocation;
import 'package:material_ui/material_ui.dart';

/// Where the phone is, only while somebody looks at the map. The value is null
/// as long as that is not known. The user was asked before, nothing here asks.
class OwnPlace extends ValueNotifier<UserLocation?> {
  OwnPlace() : super(null) {
    _life = AppLifecycleListener(onHide: _check, onShow: _check);
  }

  static const _phone = EventChannel('mesh/place');

  late final AppLifecycleListener _life;
  StreamSubscription<Object?>? _listening;
  bool _wanted = false;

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
      (e) => value = switch (e) {
        [final double lat, final double lon, final double accuracy] =>
          UserLocation(
            position: Geographic(lon: lon, lat: lat),
            accuracy: accuracy,
          ),
        _ => null, // Switched off.
      },
      onError: (Object _) => value = null,
    );
  }

  /// A place from before is not kept: the phone may be somewhere else.
  void _stop() {
    unawaited(_listening?.cancel());
    _listening = null;
    value = null;
  }

  @override
  void dispose() {
    _wanted = false;
    unawaited(_listening?.cancel());
    _life.dispose();
    super.dispose();
  }
}
