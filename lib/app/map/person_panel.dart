import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../radio/radio_snapshot.dart';
import '../../theme/mesh_theme.dart';
import 'geo.dart';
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
    final m = MeshColors.of(context);
    final place = p.place!;
    return Material(
      color: Theme.of(context).cardTheme.color,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.label,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: m.heading,
                          ),
                        ),
                        Text(
                          placeText(t, place),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (own case final own?)
                          Text(
                            awayText(t, own, place),
                            style: const TextStyle(fontSize: 16),
                          ),
                      ],
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: onClose,
                  tooltip: t.close,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            if (place.radius != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: m.skyTint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Text(t.roughPlace(p.label)),
                ),
              ),
            Column(
              children: [
                _row(m, t.lastHeard, switch (p.lastHeard) {
                  null => t.neverShort,
                  final time => ageText(t, time),
                }),
                if (p.battery case final b?)
                  _row(m, t.deviceBattery, b > 100 ? t.batteryPlugged : '$b%'),
              ],
            ),
            FilledButton.icon(
              onPressed: onMessage,
              icon: const Icon(Icons.chat_bubble_outline_rounded),
              label: Text(t.sendMessage),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _row(MeshColors m, String name, String value) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: m.line)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        spacing: 12,
        children: [
          Text(name, style: TextStyle(color: m.muted)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    ),
  );
}
