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

/// What a device does with its own position, from the settings it reported.
/// Only read, nothing here is ever sent to a device.
class DevicePace {
  const DevicePace._(this.every, this.pace);

  /// How often it has a new position at best.
  final Duration every;

  /// Null if that is too rare for a track.
  final TrackPace? pace;

  /// Null as long as no device has told its settings.
  static DevicePace? of(RadioSnapshot? data) {
    final p = data?.position;
    if (p == null) return null;
    // 0 stands for the default of the firmware: Default.h and
    // PositionModule.cpp in version 2.7.15.
    Duration seconds(int set, int normal, int router) =>
        Duration(seconds: set > 0 ? set : (data!.isRouter ? router : normal));
    const day = 24 * 60 * 60;
    final gps = seconds(p.gpsUpdateInterval, 2 * 60, day);
    final send = seconds(p.positionBroadcastSecs, 15 * 60, day ~/ 2);
    // Without smart position it sends at fixed times, however far it moved.
    if (!p.positionBroadcastSmartEnabled) return DevicePace._(send, null);
    // It cannot send a new position before its GPS has looked for one.
    final least = seconds(p.broadcastSmartMinimumIntervalSecs, 30, 30);
    final every = _longer(least, gps);
    final metres = p.broadcastSmartMinimumDistance;
    return DevicePace._(
      every,
      every > const Duration(minutes: 5)
          ? null
          : TrackPace(
              // Closer than "Detailed" would only be noise.
              _longer(every, TrackPace.detailed.every),
              metres == 0
                  ? 100
                  : metres < TrackPace.detailed.metres
                  ? TrackPace.detailed.metres
                  : metres.toDouble(),
              longest: _longer(send, every),
            ),
    );
  }

  static Duration _longer(Duration a, Duration b) => a > b ? a : b;
}
