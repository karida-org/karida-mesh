import 'dart:math';

import '../geo.dart';
import 'track_pace.dart';
import 'track_shape.dart';

/// One position from the phone.
class Fix {
  const Fix(this.time, this.at, {this.height, this.seaHeight, this.steady});
  final DateTime time;
  final Spot at;
  final double? height, seaHeight;

  /// When it arrived, in milliseconds of a clock that nobody can set.
  final int? steady;
}

/// What became of a position.
enum FixUse { kept, still, poor, jump }

/// Makes a line from positions: which of them belong to the way, and how long
/// it is. The numbers are start values, to be corrected after real walks.
class TrackLine {
  TrackLine([this.pace = TrackPace.detailed]);

  /// Goes on with a track from the disk. The next position begins a new part.
  TrackLine.from(
    TrackShape shape,
    this.metres, [
    this.pace = TrackPace.detailed,
  ]) : _parts = [for (final p in shape.parts) p.toList()],
       _cut = true;

  final TrackPace pace;

  static const poor = 50.0;

  /// Longer without a position is a gap. A few may be missing.
  Duration get silence => pace.every * 4 > _silence ? pace.every * 4 : _silence;
  static const _silence = Duration(minutes: 2);

  /// So many positions in a row prove that a jump was none, some 25 seconds.
  late final _proof = max(2, 25 ~/ pace.every.inSeconds);

  /// In metres per second. Faster than an express train in Japan is wrong.
  static const tooFast = 90.0;

  var _parts = <List<Spot>>[];
  double metres = 0;

  /// GPS rests: positions come only this often.
  Duration resting = Duration.zero;

  /// The last point of the line.
  Fix? get last => _last;
  Fix? _last;

  /// The last position that was good enough and no jump.
  Fix? _here;

  /// The time of the last position that was good enough.
  DateTime? lastGood;

  /// The phone felt a movement just now, and none before: until [now] the
  /// person was where the line ends.
  void wake(DateTime now) {
    resting = Duration.zero;
    if (lastGood != null) lastGood = now;
  }

  bool _cut = false;
  int _jumps = 0;

  bool get isEmpty => _parts.isEmpty;

  /// The part that the last kept position belongs to.
  int get part => _parts.length - 1;

  TrackShape? _shape;
  TrackShape get shape => _shape ??= TrackShape(_parts);

  /// After a pause. The way until the next position does not count.
  void cut() => _cut = true;

  FixUse add(Fix f) {
    if (f.at.accuracy > poor) return FixUse.poor;
    final last = _last;
    if (last == null || _cut) return _begin(f);
    final d = distance(last.at, f.at);
    final silent = f.time.difference(lastGood!);
    final seconds = silent.inMilliseconds / 1000;
    if (d > tooFast * (seconds < 1 ? 1 : seconds)) {
      // Again and again: then the place before was the wrong one.
      if (++_jumps < _proof) return FixUse.jump;
      return _begin(f);
    }
    _jumps = 0;
    lastGood = f.time;
    _here = f;
    // A rough position moves by itself, also while the phone lies still.
    if (d < max(f.at.accuracy, pace.metres)) {
      if (f.time.difference(last.time) < pace.longest) return FixUse.still;
      // Still there. The same place, so that the line does not grow.
      return _keep(
        Fix(f.time, last.at, height: last.height, seaHeight: last.seaHeight),
      );
    }
    if (silent > silence + resting) return _begin(f);
    metres += d;
    return _keep(f);
  }

  /// Before a pause and at the end. The way since the last point can be as long
  /// as the least distance of the pace, so it gets a point too. Not if the
  /// person only seems to have moved. True if there is a new point.
  bool end() {
    final last = _last, here = _here;
    if (last == null || here == null || _cut) return false;
    final d = distance(last.at, here.at);
    final noise = max(last.at.accuracy, here.at.accuracy);
    if (d < max(noise, TrackPace.detailed.metres)) return false;
    metres += d;
    _keep(here);
    return true;
  }

  FixUse _begin(Fix f) {
    _parts.add([]);
    lastGood = f.time;
    _here = f;
    _cut = false;
    _jumps = 0;
    return _keep(f);
  }

  FixUse _keep(Fix f) {
    _parts.last.add(f.at);
    _last = f;
    _shape = null;
    return FixUse.kept;
  }
}
