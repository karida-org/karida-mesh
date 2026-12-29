/// What a waypoint stands for. The names are stored, so they never change.
enum WaypointKind { place, meeting, car, water, danger, hut, trap, animal }

/// A place the user wants to find again. It is not sent to anybody, and
/// never gets into the log.
class Waypoint {
  const Waypoint({
    this.id = 0,
    required this.lat,
    required this.lon,
    required this.name,
    this.kind = WaypointKind.place,
    this.note = '',
    required this.made,
  });

  /// 0 as long as it is not stored.
  final int id;
  final double lat, lon;

  /// Empty if the user gave none. Then the word of the icon is shown, in the
  /// language of the phone.
  final String name;
  final String note;
  final WaypointKind kind;
  final DateTime made;

  @override
  String toString() => 'Waypoint';
}
