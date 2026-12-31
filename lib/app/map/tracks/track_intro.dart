import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';
import '../sheet_title.dart';

/// Shown once, before the phone asks for the location. True: start.
Future<bool> showTrackIntro(BuildContext context) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).cardTheme.color,
      builder: (_) => const _Intro(),
    ) ??
    false;

class _Intro extends StatelessWidget {
  const _Intro();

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
          children: [
            SheetTitle(t.recordTrack),
            const SizedBox(height: 8),
            for (final (icon, title, more) in [
              (
                Icons.smartphone_rounded,
                t.trackScreenOff,
                t.trackScreenOffMore,
              ),
              (
                Icons.my_location_rounded,
                t.trackPlaceOnly,
                t.trackPlaceOnlyMore,
              ),
              (Icons.lock_outline_rounded, t.trackStays, t.trackStaysMore),
              (Icons.battery_std_rounded, t.trackBattery, t.trackBatteryMore),
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                shape: Border(top: BorderSide(color: m.line)),
                leading: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(more, style: TextStyle(color: m.muted)),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.route_rounded),
              label: Text(t.startRecording),
            ),
          ],
        ),
      ),
    );
  }
}
