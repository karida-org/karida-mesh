import 'package:material_ui/material_ui.dart';

import '../../data/sync/sync_notes.dart';
import '../../l10n/app_localizations.dart';
import 'backup_controller.dart';

/// Gives the backup to the screens. Builds without it have none, and then the
/// app does not mention it.
class BackupScope extends InheritedNotifier<BackupController> {
  const BackupScope(BackupController? backup, {required super.child, super.key})
    : super(notifier: backup);

  static BackupController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BackupScope>()?.notifier;

  static bool exists(BuildContext context) =>
      context.getInheritedWidgetOfExactType<BackupScope>()?.notifier != null;

  /// Own waypoints and tracks go to Karida Cloud too. For questions and notes
  /// that do not change while they are open.
  static bool isOn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<BackupScope>()?.notifier?.isOn ??
      false;

  /// What deleting it here does to what is saved. Null: nothing. [kind] is one
  /// of [SyncNotes].
  static String? deleteNote(BuildContext context, String kind, int id) {
    final backup = context
        .getInheritedWidgetOfExactType<BackupScope>()
        ?.notifier;
    final t = L10n.of(context);
    if (backup == null) return null;
    if (!backup.mayBeSaved(kind, id)) return null;
    // On, but not connected yet: what is noted here is still about the other
    // person, and is forgotten as soon as this one saves.
    if (backup.isOn) return backup.deletesForOther ? null : t.backupDeletesToo;
    if (backup.deletesForOther) return t.backupDeletesOther;
    return backup.deletesLater ? t.backupDeletesLater : null;
  }
}
