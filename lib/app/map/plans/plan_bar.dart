import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/plan.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';

/// Above the map, as long as a plan is on it.
class PlanBar extends StatelessWidget {
  const PlanBar(
    this.plan, {
    required this.checked,
    required this.onClose,
    super.key,
  });
  final Plan plan;

  /// When it was as in Karida Cloud.
  final DateTime? checked;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    final when = checked == null
        ? null
        : [
            DateFormat.MMMMd(t.localeName).format(checked!),
            DateFormat.Hm(t.localeName).format(checked!),
          ].join(t.localeName == 'ja' ? ' ' : ', ');
    return Material(
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: m.line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                container: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: m.heading,
                      ),
                    ),
                    Text(
                      when == null ? t.plan : t.planAsOf(when),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: m.muted),
                    ),
                  ],
                ),
              ),
            ),
            TextButton(onPressed: onClose, child: Text(t.close)),
          ],
        ),
      ),
    );
  }
}
