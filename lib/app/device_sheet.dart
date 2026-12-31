import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../radio/radio_session.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';
import 'map/sheet_title.dart';
import 'team_text.dart';
import 'widgets.dart';

/// Nothing is connected, and nothing is on its way.
bool mayConnect(AppController c) =>
    c.state == RadioState.off || c.state == RadioState.failed;

/// How the connection is, in words that go after the name of the device.
(String, Color) deviceState(BuildContext context, AppController c) {
  final t = L10n.of(context);
  final m = MeshColors.of(context);
  return switch (c.state) {
    _ when c.isDemo => (t.demoLine, m.warning),
    _ when c.shown == null => (t.linkNone, m.muted),
    RadioState.ready => (t.linkReady, m.leaf),
    RadioState.connecting => (t.linkConnecting, m.warning),
    RadioState.reading => (t.linkReading, m.warning),
    RadioState.waiting => (t.linkWaiting, m.warning),
    RadioState.failed => (t.linkFailed, Theme.of(context).colorScheme.error),
    RadioState.off => (t.linkOff, m.muted),
  };
}

class StateDot extends StatelessWidget {
  const StateDot(this.color, {super.key});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// What matters most about the device in use. True if the user wants to see
/// the page with all devices.
Future<bool> showDevice(BuildContext context, AppController c) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).cardTheme.color,
      builder: (_) =>
          ListenableBuilder(listenable: c, builder: (_, _) => _DeviceSheet(c)),
    ) ??
    false;

class _DeviceSheet extends StatelessWidget {
  const _DeviceSheet(this.c);
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final d = c.shown;
    // It was removed in the meantime.
    if (d == null) return const SizedBox.shrink();
    final (word, color) = deviceState(context, c);
    final data = c.isReady ? c.data : null;
    final level = data?.battery;
    void all() => Navigator.pop(context, true);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SheetTitle(d.name),
            Row(
              spacing: 8,
              children: [
                StateDot(color),
                Expanded(child: Text(word)),
              ],
            ),
            const Divider(height: 1),
            if (level != null)
              _row(
                context,
                t.batteryName,
                level > 100 ? t.batteryPlugged : '$level%',
              ),
            if (d.channelId != null) _row(context, t.tabTeam, teamOf(t, d)),
            if (data != null) ...[
              _row(context, t.model, modelName(data.hardware)),
              _row(context, t.firmware, data.firmware ?? '-'),
            ],
            OutlinedButton(onPressed: all, child: Text(t.allDetails)),
            if (mayConnect(c))
              FilledButton(
                onPressed: () => unawaited(c.connect(d)),
                child: Text(t.connect),
              )
            else
              TextButton(
                onPressed: () => unawaited(c.disconnect()),
                child: Text(t.disconnect),
              ),
            if (c.devices.length > 1)
              TextButton(onPressed: all, child: Text(t.otherDevice)),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String name, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      Text(name, style: TextStyle(color: MeshColors.of(context).muted)),
      Expanded(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}
