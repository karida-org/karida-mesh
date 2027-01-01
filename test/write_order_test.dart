import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/proto/meshtastic/channel.pb.dart';
import 'package:karida_mesh/radio/device_settings.dart';
import 'package:karida_mesh/radio/write_order.dart';

import 'team_test.dart' show radio, team;

/// 0 is a gap. The first one is the main channel.
DeviceSettings at(List<int> keys) => DeviceSettings([
  for (final (i, k) in keys.indexed)
    if (k > 0)
      Channel(
        index: i,
        role: i == 0 ? Channel_Role.PRIMARY : Channel_Role.SECONDARY,
        settings: team('T$k', key: k),
      ),
], radio());

Set<String> ids(DeviceSettings d) => {
  for (final s in d.inUse) DeviceSettings.idOf(s),
};

/// Writes like the firmware does and looks after each step.
void check(DeviceSettings before, DeviceSettings target, {bool full = false}) {
  final writes = writeOrder(before, target);
  final keep = ids(before).intersection(ids(target));
  var now = before;
  for (final w in writes) {
    now = DeviceSettings([
      for (final c in now.channels) c.index == w.index ? w : c,
    ], before.lora);
    final missing = keep.difference(ids(now));
    expect(missing.length, lessThanOrEqualTo(full ? 1 : 0));
    expect(now.main, isNotNull);
  }
  expect(now.sameAs(target), isTrue);
  expect(writes.length, lessThanOrEqualTo(DeviceSettings.places + 4));
}

void main() {
  test('removing one from the middle, also with a gap', () {
    check(at([1, 2, 3, 4]), at([1, 3, 4]));
    check(at([1, 0, 2, 3]), at([1, 2]));
  });

  test('switching to another team, and back', () {
    check(at([1, 2]), at([2, 1]));
    check(at([1, 2, 3, 4]), at([3, 1, 2, 4]));
    check(at([3, 1, 2, 4]), at([1, 2, 3, 4]));
  });

  test('a swap goes first when the free place is needed later', () {
    check(at([1, 2, 3, 4, 5, 6, 7]), at([9, 4, 1, 2, 3, 5, 6, 7]));
  });

  test('nothing to do', () {
    expect(writeOrder(at([1, 2]), at([1, 2])), isEmpty);
  });

  test('any change: what stays is never missing', () {
    final random = Random(1);
    List<int> some(int most) => (List.generate(
      9,
      (i) => i + 1,
    )..shuffle(random)).sublist(0, 1 + random.nextInt(most));
    for (var i = 0; i < 10000; i++) {
      final before = some(7);
      check(at(before), at([...before]..shuffle(random)));
      check(
        at(before),
        at(
          [...before, for (var k = before.length; k < 8; k++) 20 + k]
            ..shuffle(random),
        ),
      );
    }
    for (var i = 0; i < 3000; i++) {
      check(at(some(7)), at(some(8)));
      check(at(some(8)), at(some(8)), full: true);
    }
  });

  test('a channel without its own key gets it before the main one goes', () {
    final before = DeviceSettings([
      Channel(index: 0, role: Channel_Role.PRIMARY, settings: team('A')),
      Channel(
        index: 1,
        role: Channel_Role.SECONDARY,
        settings: ChannelSettings(name: 'B'),
      ),
    ], radio());
    final target = DeviceSettings([
      Channel(
        index: 0,
        role: Channel_Role.PRIMARY,
        settings: team('N', key: 7),
      ),
      before.channels[1],
    ], radio());
    final writes = writeOrder(before, target);
    expect(writes.map((c) => c.index), [1, 0]);
    expect(writes.first.settings.psk, team('A').psk);
  });
}
