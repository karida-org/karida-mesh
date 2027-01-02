import 'package:material_ui/material_ui.dart';

import '../../../data/waypoint.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';
import '../map_input.dart';

extension WaypointKindView on WaypointKind {
  IconData get icon => switch (this) {
    WaypointKind.place => Icons.place_outlined,
    WaypointKind.meeting => Icons.flag_outlined,
    WaypointKind.car => Icons.local_parking_rounded,
    WaypointKind.hut => Icons.cabin_outlined,
    WaypointKind.camp => Icons.festival_outlined,
    WaypointKind.water => Icons.water_drop_outlined,
    WaypointKind.toilet => Icons.wc_rounded,
    WaypointKind.summit => Icons.landscape_outlined,
    WaypointKind.view => Icons.photo_camera_outlined,
    WaypointKind.danger => Icons.warning_amber_rounded,
    WaypointKind.trap => Icons.track_changes_rounded,
    WaypointKind.animal => Icons.pets_rounded,
  };

  /// The name of a waypoint of this kind, or the word of the icon.
  String title(L10n t, String name) => name.isEmpty ? word(t) : name;

  String word(L10n t) => switch (this) {
    WaypointKind.place => t.kindPlace,
    WaypointKind.meeting => t.kindMeeting,
    WaypointKind.car => t.kindParking,
    WaypointKind.hut => t.kindHut,
    WaypointKind.camp => t.kindCamp,
    WaypointKind.water => t.kindWater,
    WaypointKind.toilet => t.kindToilet,
    WaypointKind.summit => t.kindSummit,
    WaypointKind.view => t.kindView,
    WaypointKind.danger => t.kindDanger,
    WaypointKind.trap => t.kindTrap,
    WaypointKind.animal => t.kindAnimal,
  };
}

extension WaypointWords on Waypoint {
  String title(L10n t) => kind.title(t, name);

  /// What the icon means, unless the title says the same.
  String? kindWord(L10n t) => switch (kind.word(t)) {
    final word when word != title(t) => word,
    _ => null,
  };
}

extension PinWords on Pin {
  /// Written below the pin.
  String? title(L10n t) => switch (name) {
    final name? => kind.title(t, name),
    null => null,
  };

  /// Read aloud, no word twice. The colour tells whether the team has it.
  String label(L10n t) => {
    kind.word(t),
    ?(spoken ?? title(t)),
    if (plan) t.plan,
    if (team) t.tabTeam,
  }.join(', ');
}

/// Four in a row, six where there is room, fewer with large letters.
class KindChoice extends StatelessWidget {
  const KindChoice(this.chosen, {required this.onChosen, super.key});
  final WaypointKind chosen;
  final void Function(WaypointKind k) onChosen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = 8.0;
      final least = MediaQuery.textScalerOf(context).scale(14) / 14 * 72;
      final count = ((box.maxWidth + gap) ~/ (least + gap)).clamp(1, 6);
      // Twelve fill every row, except with five.
      final columns = count == 5 ? 4 : count;
      final width = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final k in WaypointKind.values)
            SizedBox(width: width - 0.01, child: _tile(context, k)),
        ],
      );
    },
  );

  Widget _tile(BuildContext context, WaypointKind k) {
    final s = Theme.of(context).colorScheme;
    final on = k == chosen;
    final color = on ? s.primary : MeshColors.of(context).heading;
    return Semantics(
      button: true,
      selected: on,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: on ? s.secondaryContainer : Theme.of(context).cardTheme.color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: on ? s.primary : MeshColors.of(context).line,
            width: on ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChosen(k),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Column(
              spacing: 4,
              children: [
                Icon(k.icon, size: 26, color: color),
                Text(
                  k.word(L10n.of(context)),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: color,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
