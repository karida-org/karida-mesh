/// A recorded way. It never gets into the log.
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
    this.loading = false,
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

  /// From another phone, and not all of its points are here yet.
  final bool loading;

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

  /// As Karida Cloud stores it.
  List<Object?> toList() => [
    part,
    time.millisecondsSinceEpoch,
    lat,
    lon,
    accuracy,
    height,
    seaHeight,
  ];

  factory TrackPoint.fromList(List<Object?> p) {
    double? number(int i) => (p[i] as num?)?.toDouble();
    return TrackPoint(
      part: p[0]! as int,
      time: DateTime.fromMillisecondsSinceEpoch(p[1]! as int),
      lat: number(2)!,
      lon: number(3)!,
      accuracy: number(4)!,
      height: number(5),
      seaHeight: number(6),
    );
  }

  @override
  String toString() => 'TrackPoint';
}
