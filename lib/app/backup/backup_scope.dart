import 'package:material_ui/material_ui.dart';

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
}
