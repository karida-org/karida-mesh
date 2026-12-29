import 'dart:typed_data';

/// What happens to the connection itself, below the Meshtastic messages.
sealed class LinkEvent {
  const LinkEvent();
}

class LinkUp extends LinkEvent {
  const LinkUp();
}

/// The connection was lost, or an attempt to connect failed.
class LinkDown extends LinkEvent {
  const LinkDown(this.reason);
  final String reason;
}

/// Bluetooth of the phone was switched on or off.
class LinkPower extends LinkEvent {
  const LinkPower({required this.on});
  final bool on;
}

/// Pairing was refused or the PIN was wrong. Trying again by itself would
/// only show the PIN question again and again.
class PairingFailed implements Exception {
  const PairingFailed(this.reason);
  final String reason;
  @override
  String toString() => 'Pairing failed: $reason';
}

/// Any other problem of the connection, with a short reason for the log.
class LinkError implements Exception {
  const LinkError(this.reason);
  final String reason;
  @override
  String toString() => reason;
}

/// One device. Real Bluetooth and the simulated radio look the same from here.
abstract class MeshLink {
  String get deviceId;
  Stream<LinkEvent> get events;

  /// The device says that messages are waiting.
  Stream<void> get dataReady;

  /// Starts to connect and returns at once. The result comes through [events].
  /// With [standing], the phone waits as long as needed until the device is
  /// near again.
  void open({required bool standing});

  /// Pairs if needed and subscribes. Called after every [LinkUp].
  Future<void> prepare();

  /// The next waiting message, or an empty list.
  Future<Uint8List> read();
  Future<void> send(Uint8List bytes);
  Future<bool> isConnected();
  Future<void> close();
  void dispose();
}
