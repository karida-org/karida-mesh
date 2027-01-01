import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/mesh_theme.dart';
import '../page_width.dart';

/// Covers the lower part of the map and tells about one thing on it.
class MapPanel extends StatelessWidget {
  const MapPanel({
    required this.title,
    required this.lines,
    required this.onClose,
    required this.children,
    super.key,
  });
  final String title;

  /// Below the title. They are read aloud together with it.
  final List<Widget> lines;
  final VoidCallback onClose;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).cardTheme.color,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
    clipBehavior: Clip.antiAlias,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: PageWidth(
        heightFactor: 1,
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
                          title,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: MeshColors.of(context).heading,
                          ),
                        ),
                        ...lines,
                      ],
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: onClose,
                  tooltip: L10n.of(context).close,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            ...children,
          ],
        ),
      ),
    ),
  );
}

/// One line with a name and its value.
class PanelRow extends StatelessWidget {
  const PanelRow(this.name, this.value, {super.key});
  final String name, value;

  @override
  Widget build(BuildContext context) {
    final m = MeshColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: m.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 12,
          children: [
            Flexible(
              flex: 2,
              child: Text(name, style: TextStyle(color: m.muted)),
            ),
            Flexible(
              flex: 3,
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
}
