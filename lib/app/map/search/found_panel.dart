import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../radio/place.dart';
import '../../../theme/mesh_theme.dart';
import '../geo.dart';
import '../map_panel.dart';
import '../map_text.dart';
import 'found_place.dart';

/// The place somebody searched for.
class FoundPanel extends StatelessWidget {
  const FoundPanel(
    this.place, {
    required this.own,
    required this.onClose,
    required this.onKeep,
    super.key,
  });
  final FoundPlace place;
  final Spot? own;
  final VoidCallback onClose, onKeep;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final muted = TextStyle(fontSize: 16, color: MeshColors.of(context).muted);
    final away = switch (own) {
      // To the middle of a lake or a town it would say little.
      final own? when !place.large => awayText(
        t,
        own,
        Place(place.at.lat, place.at.lon),
      ),
      _ => null,
    };
    return MapPanel(
      title: place.title(t),
      lines: [
        if (place.second(t) case final other?) Text(other, style: muted),
        Text(place.details(t), style: muted),
        if (away != null)
          Text(
            away,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
      ],
      onClose: onClose,
      children: [
        OutlinedButton.icon(
          onPressed: onKeep,
          icon: const Icon(Icons.add_location_alt_outlined),
          label: Text(t.setHere),
        ),
      ],
    );
  }
}
