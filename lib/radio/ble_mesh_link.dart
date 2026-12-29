import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:universal_ble/universal_ble.dart';

import 'mesh_link.dart';

/// Bluetooth interface of Meshtastic devices:
/// https://meshtastic.org/docs/development/device/client-api/
abstract final class MeshUuid {
  static const service = '6ba1b218-15a8-461f-9fa8-5dcae273eafd';
  static const toRadio = 'f75c76d2-129e-4dad-a1dd-7866124401e7';
  static const fromRadio = '2c55e69e-4993-11ed-b878-0242ac120002';
  static const fromNum = 'ed9da18c-a800-4f66-a670-aa7547e34453';
}

class BleMeshLink implements MeshLink {
  BleMeshLink(this.deviceId) {
    _subs
      ..add(
        UniversalBle.connectionChangeStream(deviceId).listen((c) {
          _emit(
            c.isConnected
                ? const LinkUp()
                : LinkDown(
                    '${c.errorCode?.name ?? 'no code'}'
                    ' (${c.nativeErrorCode ?? '-'})',
                  ),
          );
        }),
      )
      ..add(
        UniversalBle.availabilityStream.listen((s) {
          if (s == AvailabilityState.poweredOn) {
            _emit(const LinkPower(on: true));
          } else if (s == AvailabilityState.poweredOff) {
            _emit(const LinkPower(on: false));
          }
        }),
      )
      ..add(
        UniversalBle.characteristicValueStream(
          deviceId,
          MeshUuid.fromNum,
        ).listen((_) => _data.add(null)),
      );
  }

  @override
  final String deviceId;

  final _subs = <StreamSubscription<Object?>>[];
  final _events = StreamController<LinkEvent>.broadcast();
  final _data = StreamController<void>.broadcast();

  /// The PIN question of the phone stays open until somebody answers it.
  static const _pairingTime = Duration(seconds: 90);
  static const _commandTime = Duration(seconds: 15);

  @override
  Stream<LinkEvent> get events => _events.stream;
  @override
  Stream<void> get dataReady => _data.stream;

  void _emit(LinkEvent e) {
    if (!_events.isClosed) _events.add(e);
  }

  @override
  void open({required bool standing}) {
    // iPhone: a connection request never ends by itself, also in the
    // background. The automatic reconnect of iOS 17 is not used, because the
    // library then does not report the loss and the log would miss the gap.
    // Android: only autoConnect waits without a time limit.
    UniversalBle.connect(
      deviceId,
      autoConnect: standing && Platform.isAndroid,
      timeout: const Duration(days: 7),
    ).catchError((Object e) => _emit(LinkDown('connect: ${_short(e)}')));
  }

  @override
  Future<void> prepare() async {
    if (Platform.isAndroid) {
      if (await UniversalBle.isPaired(deviceId) != true) {
        try {
          await UniversalBle.pair(deviceId, timeout: _pairingTime);
        } on PairingException catch (e) {
          throw PairingFailed(_short(e));
        }
      }
      // Only makes reading faster, so an error here does not matter.
      try {
        await UniversalBle.requestMtu(deviceId, 512, timeout: _commandTime);
      } catch (_) {}
    }
    await _named(
      'services',
      UniversalBle.discoverServices(deviceId, timeout: _commandTime),
    );
    try {
      // The first protected access. On iPhone this opens the PIN question.
      await UniversalBle.subscribeNotifications(
        deviceId,
        MeshUuid.service,
        MeshUuid.fromNum,
        timeout: _pairingTime,
      );
    } on UniversalBleException catch (e) {
      if (_isPairingError(e.code)) throw PairingFailed(_short(e));
      throw LinkError('subscribe: ${_short(e)}');
    }
  }

  static bool _isPairingError(UniversalBleErrorCode code) {
    final n = code.name.toLowerCase();
    return n.contains('authentic') ||
        n.contains('authoriz') ||
        n.contains('encrypt') ||
        n.contains('pair');
  }

  static String _short(Object e) =>
      e is UniversalBleException ? e.code.name : e.runtimeType.toString();

  @override
  Future<Uint8List> read() => _named(
    'read',
    UniversalBle.read(
      deviceId,
      MeshUuid.service,
      MeshUuid.fromRadio,
      timeout: _commandTime,
    ),
  );

  @override
  Future<void> send(Uint8List bytes) => _named(
    'write',
    UniversalBle.write(
      deviceId,
      MeshUuid.service,
      MeshUuid.toRadio,
      bytes,
      timeout: _commandTime,
    ),
  );

  static Future<T> _named<T>(String step, Future<T> work) async {
    try {
      return await work;
    } catch (e) {
      throw LinkError('$step: ${_short(e)}');
    }
  }

  @override
  Future<bool> isConnected() async =>
      await UniversalBle.getConnectionState(deviceId) ==
      BleConnectionState.connected;

  @override
  Future<void> close() =>
      UniversalBle.disconnect(deviceId, timeout: const Duration(seconds: 10));

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _events.close();
    _data.close();
  }
}
