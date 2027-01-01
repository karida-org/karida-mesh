import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';

/// Meshtastic reports more than 100 while the device is charging.
String batteryText(L10n t, int level) =>
    level > 100 ? t.batteryPlugged : t.battery(level);

/// The name people know it by.
String modelName(String? hardware) =>
    hardware == 'TRACKER_T1000_E' ? 'SenseCAP T1000-E' : hardware ?? '-';

class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {this.action, super.key});
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 4, 12, 12),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              text,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: MeshColors.of(context).heading,
              ),
            ),
          ),
        ),
        ?action,
      ],
    ),
  );
}

/// A picture for a person: the first letter of the name.
class Initial extends StatelessWidget {
  const Initial(this.name, {super.key});
  final String name;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: 20,
        backgroundColor: MeshColors.of(context).skyTint,
        child: Text(
          name.characters.firstOrNull?.toUpperCase() ?? '?',
          style: TextStyle(fontWeight: FontWeight.w700, color: s.onSurface),
        ),
      ),
    );
  }
}

class EmptyNote extends StatelessWidget {
  const EmptyNote(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: MeshColors.of(context).muted),
      ),
    ),
  );
}

/// Tells whether there is little height, for example with the keyboard open.
/// [low]: only the messages and the field to write have room. [tight]: also
/// true with very large text on a small phone, then the extras are left out.
class LowRoom extends StatelessWidget {
  const LowRoom({required this.builder, super.key});
  final Widget Function(BuildContext context, bool low, bool tight) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => builder(
      context,
      box.maxHeight < 440,
      box.maxHeight < MediaQuery.textScalerOf(context).scale(16) / 16 * 400 ||
          box.maxHeight < 440,
    ),
  );
}

/// What the demo means for this page. Nothing with a real device.
class DemoNote extends StatelessWidget {
  const DemoNote(this.c, this.text, {super.key});
  final AppController c;
  final String text;

  @override
  Widget build(BuildContext context) => !c.isDemo
      ? const SizedBox.shrink()
      : Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: MeshColors.of(context).skyTint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(text),
        );
}

/// The number of new messages.
class NewCount extends StatelessWidget {
  const NewCount(this.count, {super.key});
  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: L10n.of(context).unread(count),
    excludeSemantics: true,
    child: Badge(
      backgroundColor: Theme.of(context).colorScheme.primary,
      textColor: Theme.of(context).colorScheme.onPrimary,
      label: Text(count > 99 ? '99+' : '$count'),
    ),
  );
}
