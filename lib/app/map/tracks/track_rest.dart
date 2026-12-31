import '../geo.dart';
import 'track_line.dart';
import 'track_pace.dart';

/// Notices that the person stands still. Then GPS can rest until the phone
/// feels a movement.
class TrackRest {
  TrackRest(TrackPace pace)
    : _calm = pace.every * 3 > _least ? pace.every * 3 : _least;

  static const _least = Duration(minutes: 2);

  /// While GPS rests it still looks this often, in case the phone felt nothing.
  static const check = Duration(minutes: 3);

  /// Three looks without a position, and a little more: then the app says so.
  static const patience = Duration(minutes: 10);

  /// Otherwise the recording does not look more often than during a rest.
  static bool fits(TrackPace pace) => pace.every < check;

  /// So long in one place.
  final Duration _calm;

  Fix? _place;

  /// It moves, or nobody knows.
  void clear() => _place = null;

  /// The person is no longer in the place where [f] found them before.
  bool leaves(Fix f) => _use(f) && _place != null && !_same(_place!, f);

  /// True if that is long enough in one place. Not the distance between two
  /// points of the track: with 50 metres a steep climb would look like a rest.
  bool stays(Fix f) {
    if (!_use(f)) return false;
    final place = _place;
    if (place == null || f.time.isBefore(place.time) || !_same(place, f)) {
      _place = f;
      return false;
    }
    return f.time.difference(place.time) >= _calm;
  }

  static bool _use(Fix f) => f.at.accuracy <= TrackLine.poor;

  static bool _same(Fix a, Fix b) {
    final d = distance(a.at, b.at);
    return d < TrackPace.detailed.metres ||
        d < a.at.accuracy ||
        d < b.at.accuracy;
  }
}
