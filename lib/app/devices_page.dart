import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../radio/radio_session.dart';
import '../theme/mesh_theme.dart';
import 'about_screen.dart';
import 'account/account_scope.dart';
import 'app_controller.dart';
import 'find_screen.dart';
import 'my_device.dart';
import 'widgets.dart';

class DevicesPage extends StatelessWidget {
  const DevicesPage(this.c, {super.key});
  final AppController c;

  Future<void> _find(BuildContext context) async {
    final d = await Navigator.of(context)
        .push<MyDevice>(MaterialPageRoute(builder: (_) => const FindScreen()));
    if (d != null) await c.connect(d);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageTitle(
          t.myDevices,
          action: c.devices.isEmpty
              ? null
              : IconButton.filledTonal(
                  tooltip: t.addDevice,
                  onPressed: () => _find(context),
                  icon: const Icon(Icons.add_rounded),
                ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: [
              if (c.state == RadioState.failed) _problem(context, t),
              if (c.devices.isEmpty) _first(context, t),
              for (final d in c.devices)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DeviceCard(c, d),
                ),
              const SizedBox(height: 12),
              const AccountEntry(),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AboutScreen(c.reports),
                    ),
                  ),
                  child: Text(t.aboutApp),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _problem(BuildContext context, L10n t) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Text(
      c.session!.pairingRefused ? t.pairingFailed : t.connectFailed,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );

  Widget _first(BuildContext context, L10n t) {
    final busy = c.state != RadioState.off && c.state != RadioState.failed;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              t.noDevicesTitle,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            Text(t.noDevices),
            if (busy) ...[
              const LinearProgressIndicator(),
              OutlinedButton(
                onPressed: c.disconnect,
                child: Text(t.disconnect),
              ),
            ] else
              FilledButton(
                onPressed: () => _find(context),
                child: Text(t.findDevice),
              ),
            if (!busy) ...[
              OutlinedButton(onPressed: c.startDemo, child: Text(t.tryDemo)),
              Text(
                t.tryDemoNote,
                style: TextStyle(color: MeshColors.of(context).muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard(this.c, this.d);
  final AppController c;
  final MyDevice d;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    final mine = c.session?.link.deviceId == d.id;
    final active =
        mine && c.state != RadioState.off && c.state != RadioState.failed;
    final data = mine && c.isReady ? c.data : null;
    return Card(
      shape: active
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 2,
              ),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 12,
              children: [
                Initial(d.name),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.name,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (data != null)
                        Text(
                          c.isDemo ? t.demoDevice : t.connectedNow,
                          style: TextStyle(color: m.muted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (data != null)
              Column(
                spacing: 4,
                children: [
                  _row(
                    t.model,
                    data.hardware == 'TRACKER_T1000_E'
                        ? 'SenseCAP T1000-E'
                        : data.hardware ?? '-',
                  ),
                  _row(t.firmware, data.firmware ?? '-'),
                  _row(
                    t.region,
                    data.region == 'JP' ? t.regionJp : data.region ?? '-',
                  ),
                  _row(t.radio, t.slot(data.preset ?? '-', data.slot ?? 0)),
                ],
              ),
            if (c.isDemo) ...[
              Text(t.endDemoNote, style: TextStyle(color: m.muted)),
              OutlinedButton(onPressed: c.endDemo, child: Text(t.endDemo)),
            ] else if (active)
              OutlinedButton(onPressed: c.disconnect, child: Text(t.disconnect))
            else
              FilledButton(
                onPressed: () => c.connect(d),
                child: Text(t.connect),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(String a, String b) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(flex: 2, child: Text(a)),
      Expanded(
        flex: 3,
        child: Text(b, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    ],
  );
}
