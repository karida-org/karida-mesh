import 'dart:async';

/// Fingers and the compass must not move the map at the same time. So the
/// turning waits as long as somebody touches the map, and after that it goes
/// on or ends.
class TouchHold {
  TouchHold({
    required this.isMoving,
    required this.onChange,
    required this.onStop,
  });

  /// The map still glides or zooms.
  final bool Function() isMoving;

  /// [held] has changed.
  final void Function() onChange;

  /// The user has moved the map away.
  final void Function() onStop;

  /// Long enough for the second tap of a double tap.
  static const _pause = Duration(milliseconds: 400);

  bool get held => _held;
  bool _held = false, _panned = false, _zoomed = false;
  int _fingers = 0, _most = 0;
  Timer? _calm;

  void down() {
    // A new touch counts for itself.
    if (_fingers == 0) {
      _panned = _zoomed = false;
      _most = 0;
    }
    _fingers++;
    if (_fingers > _most) _most = _fingers;
    _calm?.cancel();
    _calm = null;
    if (_held) return;
    _held = true;
    onChange();
  }

  void up() {
    if (_fingers > 0) _fingers--;
    if (_fingers == 0 && _held) _calm = Timer(_pause, _check);
  }

  /// The map has come to rest. Closer, further away or more tilted is still
  /// the same view, but [panned] alone is not.
  void moveEnded({bool panned = false, bool zoomed = false}) {
    if (!_held) return;
    // One finger that still rests cannot have zoomed. That was the end of the
    // touch before.
    final before = _fingers == 1 && _most == 1;
    _panned |= panned;
    _zoomed |= zoomed && !before;
    if (_fingers > 0) return;
    if (_panned && !_zoomed) return _end();
    if (_calm == null) _check();
  }

  void _check() {
    _calm = null;
    // Otherwise moveEnded comes later.
    if (!isMoving()) _end();
  }

  void _end() {
    final stop = _panned && !_zoomed;
    reset();
    stop ? onStop() : onChange();
  }

  void reset() {
    _calm?.cancel();
    _calm = null;
    _held = false;
    _fingers = 0;
  }
}
