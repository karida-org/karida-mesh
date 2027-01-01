/// What a waypoint stands for, in the order of the form. Karida Cloud has the
/// same twelve. The names are stored, so they never change: `car` is where the
/// car is parked.
enum WaypointKind {
  place,
  meeting,
  car,
  hut,
  camp,
  water,
  toilet,
  summit,
  view,
  danger,
  trap,
  animal,
}

/// A place the user wants to find again. It is not sent to anybody without
/// being asked for, and never gets into the log.
class Waypoint {
  const Waypoint({
    this.id = 0,
    required this.lat,
    required this.lon,
    required this.name,
    this.kind = WaypointKind.place,
    this.note = '',
    required this.made,
    this.arrived = 0,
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

  /// Grows when a change from another phone arrives. So a form that was open
  /// meanwhile cannot overwrite that change, see `WaypointStore.save`.
  final int arrived;

  @override
  String toString() => 'Waypoint';
}
