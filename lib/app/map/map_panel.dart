import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/mesh_theme.dart';
import '../page_width.dart';
import '../sideways.dart';

/// The inside of a panel: text above, then its buttons. Beside the page, the
/// [main] button is always at the bottom and only the rest scrolls.
class PanelBody extends StatelessWidget {
  const PanelBody({
    required this.children,
    this.main,
    this.after = const [],
    this.top = 16,
    super.key,
  });
  final List<Widget> children;
  final Widget? main;

  /// Less important than [main].
  final List<Widget> after;

  /// The space above, if the panel is at the bottom.
  final double top;

  Widget _column(List<Widget> children) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: children,
  );

  @override
  Widget build(BuildContext context) {
    if (!isSideways(context)) {
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, top, 20, 20),
        child: PageWidth(
          heightFactor: 1,
          child: _column([...children, ?main, ...after]),
        ),
      );
    }
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, box) => Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: _column([...children, ...after]),
              ),
            ),
            if (main case final main?)
              // Very large letters must leave something of the text.
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: box.maxHeight / 2),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: SizedBox(width: double.infinity, child: main),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Covers the lower or the right part of the map and tells about one thing on
/// it.
class MapPanel extends StatelessWidget {
  const MapPanel({
    required this.title,
    required this.lines,
    required this.onClose,
    required this.children,
    this.main,
    this.after = const [],
    super.key,
  });
  final String title;

  /// Below the title. They are read aloud together with it.
  final List<Widget> lines;
  final VoidCallback onClose;

  /// As in [PanelBody].
  final List<Widget> children, after;
  final Widget? main;

  @override
  Widget build(BuildContext context) => PanelSurface(
    child: PanelBody(
      main: main,
      after: after,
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
