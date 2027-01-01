import 'dart:math';

import '../proto/meshtastic/mesh.pb.dart';

/// Where a device was, as it told the others. Never goes into the log.
class Place {
  const Place(
    this.lat,
    this.lon, {
    this.time,
    this.precision,
    this.isSeen = false,
  });
  final double lat, lon;

  /// When the device was there. Not every device tells it.
  final DateTime? time;

  /// [time] is when the satellites were seen. Otherwise it can be when the
  /// position was sent, also if the device has not seen any for a long time.
  /// That is what the firmware does without an extra setting.
  final bool isSeen;

  /// The number of exact bits, or null if the position is exact. Many teams
  /// share only a rough position on purpose.
  final int? precision;

  static const _wrongClock = Duration(minutes: 5);

  /// Null if there is no usable position. [received] helps if the device did
  /// not tell a time.
  static Place? of(Position p, {DateTime? received}) {
    if (!p.hasLatitudeI() || !p.hasLongitudeI()) return null;
    final y = p.latitudeI, x = p.longitudeI;
    // 0, 0 is what a device without a position reports.
    if (y == 0 && x == 0) return null;
    if (y.abs() > 900000000 || x.abs() > 1800000000) return null;
    final latest = (received ?? DateTime.now()).add(_wrongClock);
    DateTime? time;
    // The first one is when the satellites were seen. The other one can be
    // when an old position was sent once more.
    for (final s in [p.timestamp, p.time]) {
      if (s < _firstTime) continue;
      final at = DateTime.fromMillisecondsSinceEpoch(s * 1000);
      if (at.isAfter(latest)) continue;
      time = at;
      break;
    }
    return Place(
      y / 1e7,
      x / 1e7,
      time: time ?? received,
      isSeen: time != null && p.timestamp == _seconds(time),
      precision: _precision(p.precisionBits, y, x),
    );
  }

  static int _seconds(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

  /// 2020. A device that does not know the time starts counting in 1970.
  static const _firstTime = 1577836800;

  /// The firmware rounds to the middle of a square, so the last bits are a one
  /// and only zeros. That tells the size when the number itself is missing, as
  /// in the list of people.
  static int? _precision(int told, int y, int x) {
    if (told > 0) return told < 32 ? told : null;
    final zeros = _zeros(y);
    return zeros >= 12 && zeros == _zeros(x) ? 31 - zeros : null;
  }

  static int _zeros(int n) {
    if (n == 0) return 0;
    var count = 0;
    while (n.isEven) {
      n = n >> 1;
      count++;
    }
    return count;
  }

  /// Around a rough position: the device is inside this circle. In metres.
  /// Null if the position is as good as exact.
  double? get radius {
    final bits = precision;
    if (bits == null || bits >= 20) return null;
    // Half the side of the square. The circle also has to hold its corners.
    final half = halfSquare(bits);
    return half * sqrt(1 + pow(cos(lat * pi / 180), 2));
  }

  static double halfSquare(int bits) => 23905787.925 * pow(0.5, bits);

  /// The one that tells more about where the device is now.
  static Place? newer(Place? old, Place? next) {
    if (old == null || next == null) return next ?? old;
    if (old.time == null) return next;
    if (next.time == null) return old;
    return next.time!.isBefore(old.time!) ? old : next;
  }

  @override
  String toString() => 'Place'; // Not by accident into the log.
}
