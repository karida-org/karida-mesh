import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/mesh_theme.dart';

/// The top of a sheet: what it is about, and a button to close it.
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            text,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: MeshColors.of(context).heading,
            ),
          ),
        ),
      ),
      IconButton.filledTonal(
        onPressed: () => Navigator.pop(context),
        tooltip: L10n.of(context).close,
        icon: const Icon(Icons.close_rounded),
      ),
    ],
  );
}
