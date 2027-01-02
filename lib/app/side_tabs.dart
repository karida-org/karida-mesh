import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';

/// The four tabs: their names and their pictures.
List<(String, Widget)> homeTabs(L10n t, AppController c) => [
  (t.tabMap, const Icon(Icons.map_outlined)),
  (
    t.tabMessages,
    ListenableBuilder(
      listenable: c,
      builder: (_, _) => Badge(
        isLabelVisible: c.unseenTotal > 0,
        label: Text('${c.unseenTotal}'),
        child: const Icon(Icons.chat_bubble_outline_rounded),
      ),
    ),
  ),
  (t.tabTeam, const Icon(Icons.group_outlined)),
  (t.tabDevices, const Icon(Icons.smartphone_rounded)),
];

/// The tabs on the left, for a phone held sideways.
class SideTabs extends StatelessWidget {
  const SideTabs(
    this.tabs, {
    required this.selected,
    required this.onSelected,
    super.key,
  });
  final List<(String, Widget)> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  /// Without the camera of the phone.
  static const double width = 74;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      border: Border(right: BorderSide(color: MeshColors.of(context).line)),
    ),
    // As much as in the bar at the bottom.
    child: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: LayoutBuilder(
        builder: (context, box) {
          // Spread over the height if there is more than they need.
          final free = box.maxHeight - MediaQuery.paddingOf(context).vertical;
          final space = ((free - 310) / 8).clamp(0.0, 18.0);
          return NavigationRail(
            scrollable: true,
            minWidth: width,
            groupAlignment: 0,
            labelType: NavigationRailLabelType.all,
            selectedIndex: selected,
            onDestinationSelected: onSelected,
            destinations: [
              for (final (name, icon) in tabs)
                NavigationRailDestination(
                  icon: icon,
                  // A long word shrinks: the map needs the width.
                  label: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: width - 4),
                    child: FittedBox(fit: BoxFit.scaleDown, child: Text(name)),
                  ),
                  padding: EdgeInsets.symmetric(vertical: space),
                ),
            ],
          );
        },
      ),
    ),
  );
}
