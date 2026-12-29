import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/mesh_theme.dart';
import 'map_kind.dart';
import 'map_settings.dart';
import 'saved_areas.dart';

/// Which map? The map behind changes at once. True: the user wants to see the
/// saved maps.
Future<bool> showMapKinds(
  BuildContext context,
  MapSettings settings,
  SavedAreas areas, {
  required VoidCallback onChosen,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: Colors.black12,
      backgroundColor: Theme.of(context).cardTheme.color,
      builder: (context) => ListenableBuilder(
        listenable: Listenable.merge([settings, areas]),
        builder: (context, _) => _Kinds(settings, areas, onChosen: onChosen),
      ),
    ) ??
    false;

class _Kinds extends StatelessWidget {
  const _Kinds(this.settings, this.areas, {required this.onChosen});
  final MapSettings settings;
  final SavedAreas areas;
  final VoidCallback onChosen;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      t.mapType,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: m.heading,
                      ),
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => Navigator.pop(context),
                  tooltip: t.close,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                for (final (kind, name) in [
                  (MapKind.karida, t.mapKarida),
                  (MapKind.photo, t.mapPhoto),
                  (MapKind.gsi, t.mapGsi),
                ])
                  Expanded(child: _picture(context, kind, name)),
              ],
            ),
            if (settings.kind == MapKind.photo)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  t.photoNames,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(t.photoNamesNote),
                value: settings.names,
                onChanged: (v) => settings.names = v,
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.download_rounded, color: m.leaf),
              title: Text(
                t.offlineMaps,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                areas.ready.isEmpty && areas.all.isNotEmpty
                    ? t.areaPartly
                    : t.offlineCount(areas.ready.length),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _picture(BuildContext context, MapKind kind, String name) {
    final s = Theme.of(context).colorScheme;
    final on = settings.kind == kind;
    return Semantics(
      button: true,
      selected: on,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          settings.kind = kind;
          onChosen();
        },
        child: Column(
          spacing: 6,
          children: [
            AspectRatio(
              aspectRatio: 108 / 84,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: on ? s.primary : s.outline,
                    width: on ? 4 : 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/map/${kind.name}.jpg',
                        fit: BoxFit.cover,
                      ),
                      if (on)
                        Align(
                          alignment: Alignment.topRight,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: CircleAvatar(
                              radius: 13,
                              backgroundColor: s.primary,
                              child: Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: s.onPrimary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Text(
              name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                color: on ? s.primary : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
