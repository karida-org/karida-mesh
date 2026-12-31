import '../geo.dart';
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
  TrackLine();

  /// Goes on with a track from the disk. The next position begins a new part.
  TrackLine.from(TrackShape shape, this.metres)
    : _parts = [for (final p in shape.parts) p.toList()],
      _cut = true;

  static const farEnough = 10.0;
  static const poor = 50.0;
  static const silence = Duration(minutes: 2);

  /// In metres per second. Faster than an express train in Japan is wrong.
  static const tooFast = 90.0;

  var _parts = <List<Spot>>[];
  double metres = 0;

  Fix? _last;

  /// The time of the last position that was good enough.
  DateTime? lastGood;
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
      if (++_jumps < 5) return FixUse.jump;
      return _begin(f);
    }
    _jumps = 0;
    lastGood = f.time;
    // A rough position moves by itself, also while the phone lies still.
    final enough = f.at.accuracy > farEnough ? f.at.accuracy : farEnough;
    if (d < enough) return FixUse.still;
    if (silent > silence) return _begin(f);
    metres += d;
    return _keep(f);
  }

  FixUse _begin(Fix f) {
    _parts.add([]);
    lastGood = f.time;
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
