import 'dart:math';

import '../../../radio/radio_snapshot.dart';

/// How often a recording looks for the position and keeps a point. The same
/// three settings with the same rule as "smart position" of Meshtastic: a
/// point when [every] and [metres] are both reached, or after [longest].
class TrackPace {
  const TrackPace(this.every, this.metres, {this.longest = _longest});

  static const _longest = Duration(minutes: 10);
  static const detailed = TrackPace(Duration(seconds: 5), 10);
  static const balanced = TrackPace(Duration(seconds: 15), 20);
  static const longBattery = TrackPace(Duration(seconds: 30), 50);

  final Duration every;
  final double metres;

  /// At the latest then there is a point, also while the person stands still.
  final Duration longest;

  /// Rougher than what this app offers itself: bends are cut off.
  bool get rough => every > longBattery.every || metres > longBattery.metres;

  @override
  bool operator ==(Object other) =>
      other is TrackPace &&
      other.every == every &&
      other.metres == metres &&
      other.longest == longest;

  @override
  int get hashCode => Object.hash(every, metres, longest);
}

/// What the user chooses. Its name is on the disk.
enum TrackChoice {
  detailed(TrackPace.detailed),
  balanced(TrackPace.balanced),
  longBattery(TrackPace.longBattery),

  /// As the connected device has it, see [DevicePace].
  device(null);

  const TrackChoice(this.pace);
  final TrackPace? pace;
}

/// Why a track cannot be recorded as a device does it.
enum DeviceLimit {
  /// It sends at fixed times, however far it moved.
  fixedTimes,

  /// Too long between two positions, because of its GPS or because it waits
  /// before it sends again.
  rare,

  /// Too far between two positions.
  far,
}

/// What a device does with its own position, from the settings it reported.
/// Only read, nothing here is ever sent to a device.
class DevicePace {
  const DevicePace._(TrackPace this.pace) : limit = null;
  const DevicePace._not(DeviceLimit this.limit) : pace = null;

  /// One of both is null.
  final TrackPace? pace;
  final DeviceLimit? limit;

  static const mostTime = Duration(minutes: 5);
  static const mostMetres = 500;
  static const _longest = Duration(hours: 1);

  /// Null as long as no device has told its settings.
  static DevicePace? of(RadioSnapshot? data) {
    final p = data?.position;
    if (p == null) return null;
    if (!p.positionBroadcastSmartEnabled) {
      return const DevicePace._not(DeviceLimit.fixedTimes);
    }
    // 0 stands for the default of the firmware: Default.h and
    // PositionModule.cpp in version 2.7.15.
    Duration seconds(int set, int normal, int router) =>
        Duration(seconds: set > 0 ? set : (data!.isRouter ? router : normal));
    const day = 24 * 60 * 60;
    // It cannot send a new position before its GPS has looked for one.
    final every = _longer(
      seconds(p.broadcastSmartMinimumIntervalSecs, 30, 30),
      seconds(p.gpsUpdateInterval, 2 * 60, day),
    );
    if (every > mostTime) return const DevicePace._not(DeviceLimit.rare);
    final set = p.broadcastSmartMinimumDistance;
    final metres = set == 0 ? 100 : set;
    if (metres > mostMetres) return const DevicePace._not(DeviceLimit.far);
    final send = seconds(p.positionBroadcastSecs, 15 * 60, day ~/ 2);
    return DevicePace._(
      TrackPace(
        // Closer than "Detailed" would only be noise.
        _longer(every, TrackPace.detailed.every),
        max(metres.toDouble(), TrackPace.detailed.metres),
        longest: send > _longest ? _longest : _longer(send, every),
      ),
    );
  }

  static Duration _longer(Duration a, Duration b) => a > b ? a : b;
}
