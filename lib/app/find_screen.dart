import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ble/universal_ble.dart';

import '../l10n/app_localizations.dart';
import '../radio/ble_mesh_link.dart';
import '../theme/mesh_theme.dart';
import 'my_device.dart';
import 'page_width.dart';
import 'phone.dart';

/// Searches for devices nearby and returns the chosen one.
class FindScreen extends StatefulWidget {
  const FindScreen({super.key});

  @override
  State<FindScreen> createState() => _FindScreenState();
}

class _FindScreenState extends State<FindScreen> {
  final _found = <String, BleDevice>{};
  StreamSubscription<BleDevice>? _sub;
  StreamSubscription<AvailabilityState>? _power;
  bool _problem = false;

  /// Only known on an iPhone. There, searching with Bluetooth off is no error,
  /// it only never finds anything.
  bool _off = false;

  static bool get _iPhone => defaultTargetPlatform == TargetPlatform.iOS;
  static bool _isOff(AvailabilityState s) =>
      _iPhone &&
      (s == AvailabilityState.poweredOff || s == AvailabilityState.resetting);

  /// What was found before can not be connected now.
  void _turnedOff() => setState(() {
    _off = true;
    _found.clear();
  });

  @override
  void initState() {
    super.initState();
    unawaited(_scan());
    // Right after the permission question Bluetooth needs a moment to start.
    _power = UniversalBle.availabilityStream.listen((s) {
      if (_isOff(s)) _turnedOff();
      if (s == AvailabilityState.poweredOn && (_problem || _off)) {
        setState(() => _off = false);
        unawaited(_scan());
      }
    });
  }

  Future<void> _scan() async {
    try {
      await UniversalBle.requestPermissions();
      if (!mounted) return;
      setState(() => _problem = false);
      // The stream tells only its first listener how it is now, and that can
      // be the connection to a device.
      if (_iPhone &&
          _isOff(await UniversalBle.getBluetoothAvailabilityState())) {
        if (mounted) _turnedOff();
        return;
      }
      await _sub?.cancel();
      if (!mounted) return;
      _sub = UniversalBle.scanStream.listen((d) {
        if (mounted) setState(() => _found[d.deviceId] = d);
      });
      await UniversalBle.startScan(
        scanFilter: ScanFilter(withServices: [MeshUuid.service]),
      );
    } catch (_) {
      if (mounted) setState(() => _problem = true);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _power?.cancel();
    unawaited(UniversalBle.stopScan().catchError((Object _) {}));
    super.dispose();
  }

  static String _distance(L10n t, int? rssi) => switch (rssi) {
    null => '',
    > -60 => t.veryNear,
    > -80 => t.near,
    _ => t.far,
  };

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    // In the order they were found, so that nothing jumps under the finger.
    final list = _found.values.toList();
    Widget tile(String id, String name, String note) => Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (note.isNotEmpty)
                    Text(note, style: TextStyle(color: m.muted)),
                ],
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, MyDevice(id, name)),
              child: Text(t.connect),
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(t.findDevice)),
      body: PageArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(_problem || _off ? t.btProblem : t.noDevices),
            // An iPhone asks for Bluetooth only once. Android asks again. The
            // page of the app in the settings cannot turn Bluetooth on.
            if (_problem && !_off && _iPhone)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: Phone.openSettings,
                  child: Text(t.openSettings),
                ),
              ),
            const SizedBox(height: 16),
            if (!_problem && !_off) ...[
              Text(
                list.isEmpty ? t.searching : t.found,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: m.heading,
                ),
              ),
              const SizedBox(height: 10),
              if (list.isEmpty) const LinearProgressIndicator(),
            ],
            for (final d in list) ...[
              tile(d.deviceId, d.name ?? d.deviceId, _distance(t, d.rssi)),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: m.skyTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.pinHelp),
                  const Text(
                    '123456',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(t.otherApp, style: TextStyle(color: m.muted)),
          ],
        ),
      ),
    );
  }
}
