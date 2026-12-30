/// A recorded way. It stays on this phone, and never gets into the log.
class Track {
  const Track({
    required this.id,
    required this.name,
    required this.started,
    required this.ended,
    required this.metres,
    required this.time,
    required this.seen,
    required this.paused,
  });
  final int id;

  /// Empty if the user gave none. Then it is called after its day, in the
  /// language of the phone.
  final String name;
  final DateTime started;

  /// Null: still open, or interrupted.
  final DateTime? ended;

  /// Without pauses and gaps.
  final double metres;

  /// Without pauses.
  final Duration time;

  /// The last moment the recording was certainly running.
  final DateTime seen;
  final bool paused;

  @override
  String toString() => 'Track';
}

/// One position of a track.
class TrackPoint {
  const TrackPoint({
    required this.part,
    required this.time,
    required this.lat,
    required this.lon,
    required this.accuracy,
    this.height,
    this.seaHeight,
  });

  /// A new part begins after a pause or a gap.
  final int part;
  final DateTime time;
  final double lat, lon, accuracy;

  /// In metres, as satellites measure it. In Japan that is some 30 to 40
  /// metres more than on a map.
  final double? height;

  /// Above the sea, only from phones that know it.
  final double? seaHeight;

  @override
  String toString() => 'TrackPoint';
}
