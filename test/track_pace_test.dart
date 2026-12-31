import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/map/tracks/track_line.dart';
import 'package:karida_mesh/app/map/tracks/track_pace.dart';
import 'package:karida_mesh/app/map/tracks/track_rest.dart';
import 'package:karida_mesh/proto/meshtastic/config.pb.dart';
import 'package:karida_mesh/proto/meshtastic/mesh.pb.dart';
import 'package:karida_mesh/radio/radio_snapshot.dart';

import 'track_phone_mock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final t0 = DateTime(2026, 12, 29, 9);
  Fix fix(double metres, int seconds, {double accuracy = 5}) =>
      fixAt(t0.add(Duration(seconds: seconds)), metres, accuracy: accuracy);

  group('as the device has it', () {
    DevicePace of(
      Config_PositionConfig p, {
      Config_DeviceConfig_Role role = Config_DeviceConfig_Role.CLIENT,
    }) => DevicePace.of(
      RadioSnapshot()
        ..add(FromRadio(config: Config(position: p)))
        ..add(
          FromRadio(
            config: Config(device: Config_DeviceConfig(role: role)),
          ),
        ),
    )!;

    test('nothing is known without its settings', () {
      expect(DevicePace.of(null), isNull);
      expect(DevicePace.of(RadioSnapshot()), isNull);
    });

    test('its own values', () {
      final d = of(
        Config_PositionConfig(
          positionBroadcastSmartEnabled: true,
          broadcastSmartMinimumDistance: 40,
          broadcastSmartMinimumIntervalSecs: 20,
          gpsUpdateInterval: 10,
          positionBroadcastSecs: 600,
        ),
      );
      expect(d.pace, const TrackPace(Duration(seconds: 20), 40));
      expect(d.pace!.rough, isFalse);
    });

    test('0 is the default of the firmware', () {
      final d = of(Config_PositionConfig(positionBroadcastSmartEnabled: true));
      expect(
        d.pace,
        const TrackPace(
          Duration(minutes: 2),
          100,
          longest: Duration(minutes: 15),
        ),
      );
      expect(d.pace!.rough, isTrue);
    });

    test('never closer than "Detailed"', () {
      final p = of(
        Config_PositionConfig(
          positionBroadcastSmartEnabled: true,
          broadcastSmartMinimumDistance: 1,
          broadcastSmartMinimumIntervalSecs: 1,
          gpsUpdateInterval: 1,
        ),
      ).pace!;
      expect((p.every, p.metres), (const Duration(seconds: 5), 10));
    });

    test('too rare for a track', () {
      final fixed = of(Config_PositionConfig(positionBroadcastSecs: 900));
      expect((fixed.pace, fixed.every), (null, const Duration(minutes: 15)));
      final router = of(
        Config_PositionConfig(positionBroadcastSmartEnabled: true),
        role: Config_DeviceConfig_Role.ROUTER,
      );
      expect((router.pace, router.every), (null, const Duration(days: 1)));
    });
  });

  group('the rules of the line', () {
    test('a point only after the least distance', () {
      final l = TrackLine(TrackPace.longBattery)..add(fix(0, 0));
      expect(l.add(fix(49, 30)), FixUse.still);
      expect(l.add(fix(50.1, 60)), FixUse.kept);
    });

    test('at the latest a point in the same place', () {
      final l = TrackLine()..add(fix(0, 0));
      for (var s = 5; s < 600; s += 5) {
        expect(l.add(fix(8, s)), FixUse.still);
      }
      expect(l.add(fix(8, 600)), FixUse.kept);
      expect(l.last!.time, t0.add(const Duration(minutes: 10)));
      expect(l.shape.parts.single, hasLength(2));
      expect(l.shape.all.last.lat, l.shape.all.first.lat);
      expect(l.metres, 0);
    });

    test('positions every 2 minutes make no gaps', () {
      final l = TrackLine(const TrackPace(Duration(minutes: 2), 100));
      for (var i = 0; i < 5; i++) {
        // One is missing.
        if (i != 2) expect(l.add(fix(150.0 * i, 121 * i)), FixUse.kept);
      }
      expect(l.shape.gaps, isEmpty);
      expect(l.add(fix(5000, 121 * 4 + 481)), FixUse.kept);
      expect(l.shape.gaps, hasLength(1));
    });

    test('a jump is proved by some 25 seconds of positions', () {
      final l = TrackLine(TrackPace.longBattery)..add(fix(0, 0));
      expect(l.add(fix(90000, 30)), FixUse.jump);
      expect(l.add(fix(90000, 60)), FixUse.kept);
      expect(l.shape.gaps, hasLength(1));
    });

    test('a rest is no gap, a tunnel after it is one', () {
      final l = TrackLine()
        ..add(fix(0, 0))
        ..resting = TrackRest.check
        ..wake(t0.add(const Duration(hours: 2)));
      expect(l.add(fix(30, 7220)), FixUse.kept);
      expect(l.shape.gaps, isEmpty);
      expect(l.add(fix(3000, 7220 + 300)), FixUse.kept);
      expect(l.shape.gaps, hasLength(1));
    });

    test('found somewhere else by the check during a rest: no gap', () {
      final l = TrackLine()
        ..add(fix(0, 0))
        ..resting = TrackRest.check;
      expect(l.add(fix(200, 185)), FixUse.kept);
      expect(l.shape.gaps, isEmpty);
      expect(l.metres, closeTo(200, 0.1));
      // The checks found nothing for a long time.
      expect(l.add(fix(900, 185 + 1200)), FixUse.kept);
      expect(l.shape.gaps, hasLength(1));
    });
  });

  group('standing still', () {
    test('after 2 minutes in one place', () {
      final r = TrackRest(TrackPace.detailed);
      for (var s = 0; s < 120; s += 5) {
        expect(r.stays(fix(s % 9, s)), isFalse);
      }
      expect(r.stays(fix(3, 120)), isTrue);
      expect(r.leaves(fix(8, 125)), isFalse);
      expect(r.leaves(fix(30, 130, accuracy: 35)), isFalse);
      expect(r.leaves(fix(30, 135)), isTrue);
    });

    test('a steep climb with "Long battery" is no rest', () {
      final r = TrackRest(TrackPace.longBattery);
      // 1 km an hour: 50 metres take 3 minutes.
      for (var s = 0; s < 1800; s += 30) {
        expect(r.stays(fix(s * 0.28, s, accuracy: 10)), isFalse);
      }
    });

    test('rough positions prove nothing', () {
      final r = TrackRest(TrackPace.detailed);
      for (var s = 0; s < 600; s += 5) {
        expect(r.stays(fix(0, s, accuracy: 60)), isFalse);
        expect(r.leaves(fix(900, s, accuracy: 60)), isFalse);
      }
    });

    test('the clock was set back', () {
      final r = TrackRest(TrackPace.detailed)..stays(fix(0, 7200));
      expect(r.stays(fix(0, 0)), isFalse);
      expect(r.stays(fix(0, 120)), isTrue);
    });
  });
}
