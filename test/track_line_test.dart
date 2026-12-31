import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/map/geo.dart';
import 'package:karida_mesh/app/map/tracks/track_line.dart';
import 'package:karida_mesh/app/map/tracks/track_shape.dart';

import 'track_phone_mock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final t0 = DateTime(2026, 12, 29, 9);
  Fix fix(double metres, int seconds, {double accuracy = 5}) =>
      fixAt(t0.add(Duration(seconds: seconds)), metres, accuracy: accuracy);

  test('counts the way, but not standing still', () {
    final l = TrackLine();
    expect(l.add(fix(0, 0)), FixUse.kept);
    expect(l.add(fix(6, 5)), FixUse.still);
    expect(l.add(fix(12, 10)), FixUse.kept);
    for (var i = 0; i < 100; i++) {
      expect(l.add(fix(12 + i % 8, 15 + 5 * i)), FixUse.still);
    }
    expect(l.metres, closeTo(12, 0.1));
    expect(l.shape.parts.single, hasLength(2));
  });

  // As on the first real walk: more than two minutes in one place, the last
  // ones too rough to use, and then off.
  test('standing at the start makes no dotted line', () {
    final l = TrackLine()..add(fix(0, 0, accuracy: 20));
    for (var i = 1; i <= 23; i++) {
      expect(l.add(fix(i % 9, 5 * i, accuracy: 20)), FixUse.still);
    }
    for (var i = 24; i <= 29; i++) {
      expect(l.add(fix(100, 5 * i, accuracy: 130)), FixUse.poor);
    }
    expect(l.add(fix(20, 150, accuracy: 17)), FixUse.kept);
    expect(l.shape.gaps, isEmpty);
    expect(l.metres, closeTo(20, 0.1));
  });

  test('a rough position moves by itself', () {
    final l = TrackLine()..add(fix(0, 0));
    expect(l.add(fix(25, 5, accuracy: 30)), FixUse.still);
    expect(l.add(fix(35, 10, accuracy: 30)), FixUse.kept);
    expect(l.add(fix(500, 15, accuracy: 51)), FixUse.poor);
  });

  test('a jump is left out, unless it stays there', () {
    final l = TrackLine()..add(fix(0, 0));
    expect(l.add(fix(5000, 5)), FixUse.jump);
    expect(l.add(fix(15, 10)), FixUse.kept);
    for (var i = 0; i < 4; i++) {
      expect(l.add(fix(90000, 15 + i)), FixUse.jump);
    }
    expect(l.add(fix(90000, 20)), FixUse.kept);
    expect(l.shape.parts, hasLength(2));
    expect(l.metres, closeTo(15, 0.1));
  });

  test('a jump after a long rest is still a jump', () {
    final l = TrackLine()..add(fix(0, 0));
    for (var s = 5; s <= 600; s += 5) {
      l.add(fix(2, s));
    }
    expect(l.add(fix(5000, 605)), FixUse.jump);
    expect(l.add(fix(12, 610)), FixUse.kept);
    expect(l.metres, closeTo(12, 0.1));
  });

  test('a tunnel is a gap and not distance', () {
    final l = TrackLine()
      ..add(fix(0, 0))
      ..add(fix(20, 15))
      ..add(fix(2000, 15 + 600));
    expect(l.metres, closeTo(20, 0.1));
    expect(l.shape.gaps, hasLength(1));
  });

  test('a long rest is no gap', () {
    final l = TrackLine()..add(fix(0, 0));
    for (var s = 5; s < 1800; s += 5) {
      l.add(fix(2, s));
    }
    expect(l.add(fix(15, 1805)), FixUse.kept);
    expect(l.shape.gaps, isEmpty);
  });

  test('goes on with a track from the disk in a new part', () {
    final old = TrackShape([
      [const Spot(30, 139), const Spot(30.001, 139)],
    ]);
    final l = TrackLine.from(old, 111);
    expect(l.shape.parts.single, hasLength(2));
    expect(l.add(fix(500, 9000)), FixUse.kept);
    expect((l.part, l.metres), (1, 111));
    // What was drawn before stays as it was.
    expect(old.parts.single, hasLength(2));
  });

  test('a new shape only when the line has changed', () {
    final l = TrackLine()..add(fix(0, 0));
    final before = l.shape;
    l.add(fix(3, 5));
    expect(l.shape, same(before));
    l.add(fix(20, 10));
    expect(l.shape, isNot(same(before)));
  });
}
