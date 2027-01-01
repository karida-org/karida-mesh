import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/mesh_theme.dart';
import '../account/account_parts.dart';
import 'backup_controller.dart';

/// After the first sign-in: whether waypoints and tracks are saved. Two buttons
/// and no switch that is on already: exact places need a clear yes. Saving is
/// the large button, but not if what is on this phone may belong to somebody
/// else.
class BackupQuestion extends StatefulWidget {
  const BackupQuestion(this.backup, {super.key});
  final BackupController backup;

  @override
  State<BackupQuestion> createState() => _BackupQuestionState();
}

class _BackupQuestionState extends State<BackupQuestion> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.backup.shown();
    });
  }

  void _save() => _answer(on: true);
  void _notNow() => _answer(on: false);

  void _answer({required bool on}) {
    if (widget.backup.choose(on: on)) return;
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
            _Reason(Icons.place_outlined, t.backupWhat, t.backupWhatMore),
            _Reason(Icons.block_rounded, t.backupNotSaved, t.backupNot),
            const SizedBox(height: 4),
          ],
        ),
      ),
      Muted(
        count == (waypoints: 0, tracks: 0)
            ? t.backupEmpty
            : t.backupHere(t.backupCount(count.waypoints, count.tracks)),
      ),
      if (b.other) ...[
        FilledButton(onPressed: _notNow, child: _Label(t.backupNotNow)),
        OutlinedButton(onPressed: _save, child: _Label(t.backup)),
      ] else ...[
        FilledButton(onPressed: _save, child: _Label(t.backup)),
        OutlinedButton(onPressed: _notNow, child: _Label(t.backupNotNow)),
      ],
      Center(child: Muted(t.backupLater)),
    ]);
  }
}

/// In the middle also when large text needs two lines.
class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(text, textAlign: TextAlign.center);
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
