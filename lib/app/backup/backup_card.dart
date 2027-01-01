import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../account/account_parts.dart';
import '../map/map_text.dart';
import 'backup_controller.dart';

/// On the account page: the switch, how far saving is, and the way to delete
/// what is saved.
class BackupCard extends StatefulWidget {
  const BackupCard(this.backup, {super.key});
  final BackupController backup;

  @override
  State<BackupCard> createState() => _BackupCardState();
}

class _BackupCardState extends State<BackupCard> {
  /// "5 minutes ago" gets older.
  late final _clock = Timer.periodic(
    const Duration(seconds: 20),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _clock;
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  BackupController get _b => widget.backup;

  Future<void> _switch(bool on) async {
    // What is here may belong to the person who was signed in before.
    if (on && _b.other) {
      final t = L10n.of(context);
      final yes = await _ask(
        title: t.backupOtherAsk,
        text: [
          t.backupOther,
          t.backupCount(_b.count.waypoints, _b.count.tracks),
        ].join('\n\n'),
        button: t.backupOtherYes,
      );
      if (!yes) return;
    }
    if (_b.choose(on: on) || !mounted) return;
    _tell(ScaffoldMessenger.of(context), L10n.of(context).accountProblem);
  }

  Future<void> _delete() async {
    final t = L10n.of(context);
    final yes = await _ask(
      title: t.backupDeleteAsk,
      text: t.backupDeleteNote,
      button: t.deleteArea,
    );
    if (!yes) return;
    final messenger = mounted ? ScaffoldMessenger.of(context) : null;
    final done = await _b.delete();
    if (messenger == null) return;
    _tell(
      messenger,
      done
          ? t.backupGone
          : _b.isOn
          ? t.accountProblem
          : t.backupDeleteFailed,
    );
  }

  void _tell(ScaffoldMessengerState messenger, String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<bool> _ask({
    required String title,
    required String text,
    required String button,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (x) => AlertDialog(
          scrollable: true,
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(x, false),
              child: Text(L10n.of(x).cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(x, true),
              child: Text(button),
            ),
          ],
        ),
      ) ??
      false;

  /// Never "all saved" while something is waiting.
  String _status(L10n t) {
    if (_b.deleting) return t.backupDeleting;
    if (!_b.isOn) return _b.wasDeleted ? t.backupDeleted : t.backupOff;
    final waiting = _b.waiting, saved = _b.savedAt;
    if (_b.isRunning) {
      return waiting > 0 ? t.backupRunning(waiting) : t.backupChecking;
    }
    if (waiting > 0) {
      return _b.failed ? t.backupWaitsNet(waiting) : t.backupWaits(waiting);
    }
    if (_b.isLoading) return t.backupLoading;
    if (saved == null) return t.backupSoon;
    final age = ageText(t, saved), partial = _b.partial;
    return partial > 0 ? t.backupPartial(partial, age) : t.backupSaved(age);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final count = _b.count;
    final color = Theme.of(context).colorScheme.primary;
    return Parts([
      Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            SwitchListTile(
              value: _b.isOn,
              onChanged: _b.deleting ? null : _switch,
              title: Text(
                t.backup,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(_status(t)),
            ),
            if (_b.isOn) ...[
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                dense: true,
                leading: Icon(Icons.place_outlined, color: color),
                title: Text(t.backupWaypoints(count.waypoints)),
              ),
              ListTile(
                dense: true,
                leading: Icon(Icons.route_rounded, color: color),
                title: Text(t.backupTracks(count.tracks)),
              ),
            ],
          ],
        ),
      ),
      if (_b.isOn && !_b.isRunning && _b.refused > 0)
        ProblemText(t.backupRefused(_b.refused)),
      if (_b.isOn) Muted(t.backupStops),
      Muted('${t.backupNotSaved}: ${t.backupNot}'),
      TextButton.icon(
        onPressed: _b.deleting ? null : _delete,
        icon: const Icon(Icons.delete_outline_rounded),
        label: Text(t.backupDelete),
      ),
    ]);
  }
}
