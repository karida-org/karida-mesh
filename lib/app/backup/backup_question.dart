import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/mesh_theme.dart';
import '../account/account_parts.dart';
import 'backup_controller.dart';

/// After the first sign-in: whether waypoints and tracks are saved. Nothing is
/// sent before the person goes on from here. Switched on at first, but not if
/// what is on this phone may belong to somebody else.
class BackupQuestion extends StatefulWidget {
  const BackupQuestion(this.backup, {super.key});
  final BackupController backup;

  @override
  State<BackupQuestion> createState() => _BackupQuestionState();
}

class _BackupQuestionState extends State<BackupQuestion> {
  late bool _on = !widget.backup.other;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.backup.shown();
    });
  }

  void _answer() {
    if (widget.backup.choose(on: _on)) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(L10n.of(context).accountProblem)));
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final b = widget.backup;
    final count = b.count;
    return Parts([
      Center(
        child: Icon(
          Icons.cloud_outlined,
          size: 56,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      Heading(t.backupQuestion),
      if (b.other)
        Card(
          child: ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: Text(t.backupOther),
          ),
        ),
      Card(
        child: Column(
          spacing: 4,
          children: [
            const SizedBox(height: 4),
            _Reason(Icons.smartphone_rounded, t.backupNewPhone),
            _Reason(
              Icons.lock_outline_rounded,
              t.backupOnlyYou,
              t.backupOnlyYouNote,
            ),
            _Reason(Icons.block_rounded, t.backupNotSaved, t.backupNot),
            const SizedBox(height: 4),
          ],
        ),
      ),
      Card(
        clipBehavior: Clip.antiAlias,
        child: SwitchListTile(
          value: _on,
          onChanged: (v) => setState(() => _on = v),
          title: Text(
            t.backup,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            count == (waypoints: 0, tracks: 0)
                ? t.backupEmpty
                : t.backupCount(count.waypoints, count.tracks),
          ),
        ),
      ),
      FilledButton(onPressed: _answer, child: Text(t.backupContinue)),
      Center(child: Muted(t.backupLater)),
    ]);
  }
}

class _Reason extends StatelessWidget {
  const _Reason(this.icon, this.title, [this.more]);
  final IconData icon;
  final String title;
  final String? more;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: more == null
        ? null
        : Text(more!, style: TextStyle(color: MeshColors.of(context).muted)),
  );
}
