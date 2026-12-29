import '../map/geo.dart';

/// One position from the phone.
class Fix {
  const Fix(this.time, this.at, {this.height, this.speed});
  final DateTime time;
  final Spot at;
  final double? height, speed;
}

/// What became of a position.
enum FixUse { kept, still, poor, jump }

/// Makes a line from positions. The start values from the plan, to be corrected
/// after the first walk.
class TrackLine {
  static const farEnough = 10.0;
  static const poor = 50.0;
  static const silence = Duration(minutes: 2);

  /// In metres per second. Faster than an express train in Japan is wrong.
  static const tooFast = 90.0;

  /// A new part begins after a pause or a gap.
  final parts = <List<Spot>>[];
  double metres = 0;

  Fix? _last;
  DateTime? _lastGood;
  bool _cut = false;
  int _jumps = 0;

  /// After a pause. The way until the next position does not count.
  void cut() => _cut = true;

  FixUse add(Fix f) {
    if (f.at.accuracy > poor) return FixUse.poor;
    final last = _last;
    if (last == null || _cut) return _begin(f);
    final d = distance(last.at, f.at);
    final silent = f.time.difference(_lastGood!);
    final seconds = f.time.difference(last.time).inMilliseconds / 1000;
    if (d > tooFast * (seconds < 1 ? 1 : seconds)) {
      // Again and again: then the place before was the wrong one.
      if (++_jumps < 5) return FixUse.jump;
      return _begin(f);
    }
    _jumps = 0;
    _lastGood = f.time;
    // A rough position moves by itself, also while the phone lies still.
    final enough = f.at.accuracy > farEnough ? f.at.accuracy : farEnough;
    if (d < enough) return FixUse.still;
    if (silent > silence) return _begin(f);
    metres += d;
    parts.last.add(f.at);
    _last = f;
    return FixUse.kept;
  }

  FixUse _begin(Fix f) {
    parts.add([f.at]);
    _last = f;
    _lastGood = f.time;
    _cut = false;
    _jumps = 0;
    return FixUse.kept;
  }

  /// From the end of each part to the beginning of the next one.
  List<List<Spot>> get gaps => [
    for (var i = 1; i < parts.length; i++) [parts[i - 1].last, parts[i].first],
  ];
}
