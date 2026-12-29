import 'dart:async';
import 'dart:io';

import 'package:geolocator_android/geolocator_android.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:maplibre/maplibre.dart' show Geographic, UserLocation;
import 'package:material_ui/material_ui.dart';

/// Where the phone is, only while somebody looks at the map. The user was
/// asked before, nothing here asks again.
class OwnPlace {
  OwnPlace({required this._plain, required this.onNo}) {
    _life = AppLifecycleListener(onHide: _check, onShow: _check);
  }

  late final AppLifecycleListener _life;
  final _places = StreamController<UserLocation>.broadcast();

  /// The last place, for a map that begins to listen a moment later.
  UserLocation? _last;
  late final Stream<UserLocation> places = Stream.multi((to) {
    if (_last case final last?) to.add(last);
    to.addStream(_places.stream);
  });

  StreamSubscription<Position>? _listening;
  Timer? _again;
  bool _wanted = false, _closed = false;

  set wanted(bool v) {
    if (v == _wanted) return;
    _wanted = v;
    // Too old when it is wanted again.
    if (!v) _last = null;
    _check();
  }

  /// In towns, networks make the place more exact than satellites alone. On
  /// Android that comes from Google, and it can be switched off. Google then
  /// asks the user to turn it on. After a no, only the phone itself is used.
  final void Function() onNo;
  bool _plain;

  LocationSettings get _settings => Platform.isAndroid
      ? AndroidSettings(distanceFilter: 3, forceLocationManager: _plain)
      : const LocationSettings(distanceFilter: 3);

  static bool get _open => switch (WidgetsBinding.instance.lifecycleState) {
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => false,
    _ => true,
  };

  void _check() {
    if (!_wanted || !_open || _closed) return _stop();
    _again?.cancel();
    _listening ??= GeolocatorPlatform.instance
        .getPositionStream(locationSettings: _settings)
        .listen(
          (p) {
            if (_closed) return;
            final now = _last = UserLocation(
              position: Geographic(lon: p.longitude, lat: p.latitude),
              accuracy: p.accuracy,
            );
            _places.add(now);
          },
          onError: (Object _) => _problem(),
          onDone: _retry,
        );
  }

  Future<void> _problem() async {
    _stop();
    if (Platform.isAndroid && !_plain) {
      final on = await GeolocatorPlatform.instance.isLocationServiceEnabled();
      // Everything is switched on, so it was a no to the question.
      if (on && !_closed) {
        _plain = true;
        onNo();
        return _check();
      }
    }
    // Switched off, for example. It may come back.
    _retry();
  }

  void _retry() {
    _stop();
    if (_wanted && !_closed) {
      _again = Timer(const Duration(seconds: 10), _check);
    }
  }

  void _stop() {
    _again?.cancel();
    unawaited(_listening?.cancel());
    _listening = null;
  }

  void dispose() {
    _closed = true;
    _stop();
    _life.dispose();
    unawaited(_places.close());
  }
}
