import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../radio/radio_snapshot.dart';
import '../../theme/mesh_theme.dart';
import 'geo.dart';
import 'map_panel.dart';
import 'map_text.dart';

/// What we know about one person on the map.
class PersonPanel extends StatelessWidget {
  const PersonPanel(
    this.p, {
    required this.own,
    required this.onClose,
    required this.onMessage,
    super.key,
  });
  final Peer p;

  /// Where the phone is, if the user wants to share that with the app.
  final Spot? own;
  final VoidCallback onClose, onMessage;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final place = p.place!;
    final away = own == null ? null : awayText(t, own!, place);
    return MapPanel(
      title: p.label,
      lines: [
        Text(
          placeText(t, place),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        if (away != null) Text(away, style: const TextStyle(fontSize: 16)),
      ],
      onClose: onClose,
      children: [
        if (place.radius != null)
          DecoratedBox(
            decoration: BoxDecoration(
              color: MeshColors.of(context).skyTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(t.roughPlace(p.label)),
            ),
          ),
        Column(
          children: [
            PanelRow(t.lastHeard, switch (p.lastHeard) {
              null => t.neverShort,
              final time => ageText(t, time),
            }),
            if (p.battery case final b?)
              PanelRow(t.deviceBattery, b > 100 ? t.batteryPlugged : '$b%'),
          ],
        ),
        FilledButton.icon(
          onPressed: onMessage,
          icon: const Icon(Icons.chat_bubble_outline_rounded),
          label: Text(t.sendMessage),
        ),
      ],
    );
  }
}
