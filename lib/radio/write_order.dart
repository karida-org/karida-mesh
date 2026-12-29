import '../proto/meshtastic/channel.pb.dart';
import 'device_settings.dart';

/// The channels to write, one by one, to get from [before] to [target].
///
/// The connection can end after each of them, and then the device may keep
/// what it has. So a channel that stays is always somewhere on the device: it
/// is at its new place before something else takes the old one. If two only
/// change places, one waits at a free place meanwhile.
///
/// With all places in use there is no free one. Then a channel can be missing
/// for one step.
List<Channel> writeOrder(DeviceSettings before, DeviceSettings target) {
  final now = [...before.channels];
  final writes = <Channel>[];
  String id(Channel c) => DeviceSettings.idOf(c.settings);
  bool used(Channel c) => c.role != Channel_Role.DISABLED;
  final needed = {for (final c in target.channels.where(used)) id(c)};
  void write(int i, Channel c) => writes.add(now[i] = c);

  // Without an own key they would change together with the main channel.
  for (final i in before.borrowed) {
    if (needed.contains(id(now[i]))) write(i, now[i]);
  }

  // From the last to the first, so the main channel changes late.
  const last = DeviceSettings.places - 1;
  bool open(int i) => !DeviceSettings.sameChannel(now[i], target.channels[i]);
  bool isSafe(int i) =>
      !used(now[i]) ||
      !needed.contains(id(now[i])) ||
      (used(target.channels[i]) && id(target.channels[i]) == id(now[i])) ||
      now.indexed.any((e) => e.$1 != i && used(e.$2) && id(e.$2) == id(now[i]));
  bool isNew(int i) =>
      used(target.channels[i]) &&
      !now.any((c) => used(c) && id(c) == id(target.channels[i]));
  while (true) {
    final left = [
      for (var i = last; i >= 0; i--)
        if (open(i)) i,
    ];
    if (left.isEmpty) return writes;
    // New channels come last: a free place may still be needed.
    final next =
        left.where((i) => isSafe(i) && !isNew(i)).firstOrNull ??
        left.where((i) => !isSafe(i)).firstOrNull ??
        left.first;
    if (!isSafe(next)) {
      final free = [
        for (var i = 1; i < now.length; i++)
          if (!used(now[i]) || (open(i) && isSafe(i))) i,
      ].firstOrNull;
      if (free != null) {
        write(
          free,
          now[next].deepCopy()
            ..index = free
            ..role = Channel_Role.SECONDARY,
        );
      }
    }
    write(next, target.channels[next]);
  }
}
