import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../radio/radio_session.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';

/// Answers on every screen: is my device connected?
class LinkLine extends StatelessWidget {
  const LinkLine(this.c, {this.inset = 20, super.key});
  final AppController c;

  /// The space at the sides. None on a page that has its own.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    final (word, color) = switch (c.state) {
      _ when c.isDemo => (t.demoLine, m.warning),
      RadioState.ready => (t.linkReady, m.leaf),
      RadioState.connecting => (t.linkConnecting, m.warning),
      RadioState.reading => (t.linkReading, m.warning),
      RadioState.waiting => (t.linkWaiting, m.warning),
      RadioState.failed => (t.linkFailed, Theme.of(context).colorScheme.error),
      RadioState.off => (c.current == null ? t.linkNone : t.linkOff, m.muted),
    };
    final level = c.isReady ? c.data!.battery : null;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Padding(
        padding: EdgeInsets.fromLTRB(inset, 12, inset, 8),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                word,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            if (level != null)
              Semantics(
                label: batteryText(t, level),
                excludeSemantics: true,
                child: Row(
                  children: [
                    Icon(
                      level > 100
                          ? Icons.battery_charging_full_rounded
                          : Icons.battery_std_rounded,
                      size: 20,
                      color: m.muted,
                    ),
                    if (level <= 100)
                      Text('$level%', style: TextStyle(color: m.muted)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Meshtastic reports more than 100 while the device is charging.
String batteryText(L10n t, int level) =>
    level > 100 ? t.batteryPlugged : t.battery(level);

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
