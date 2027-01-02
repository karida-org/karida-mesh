import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme/mesh_theme.dart';
import 'app_controller.dart';
import 'device_sheet.dart';
import 'widgets.dart';

/// Answers on every screen: which device is it, and is it connected?
class DeviceLine extends StatelessWidget {
  const DeviceLine(
    this.c, {
    this.inset = 20,
    this.onDevices,
    this.onSheet,
    super.key,
  });
  final AppController c;

  /// The space at the sides. None on a page that has its own.
  final double inset;

  /// Opens the page with all devices. Without it, the line only shows.
  final VoidCallback? onDevices;

  /// Something about the device is open now, or closed again.
  final ValueChanged<bool>? onSheet;

  Future<void> _open(BuildContext context) async {
    // The demo is ended on that page, and a first device is added there.
    var all = true;
    if (_named) {
      onSheet?.call(true);
      all = await showDevice(context, c);
      onSheet?.call(false);
    }
    if (all) onDevices!();
  }

  /// A name can have 36 letters. The state has to stay readable.
  static String _short(String name) =>
      name.characters.length > 20 ? '${name.characters.take(19)}…' : name;

  bool get _named => !c.isDemo && c.shown != null;

  // It is on every page, and very large letters would leave nothing of them.
  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 2,
    child: Builder(builder: _line),
  );

  Widget _line(BuildContext context) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    final (word, color) = deviceState(context, c);
    final level = c.isReady ? c.data!.battery : null;
    final line = Padding(
      padding: EdgeInsets.fromLTRB(inset, 12, inset, 8),
      child: Row(
        children: [
          StateDot(color),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        if (_named)
                          TextSpan(
                            text: '${_short(c.shown!.name)}  ',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        TextSpan(
                          text: word,
                          style: _named
                              ? TextStyle(color: m.muted)
                              : const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
                if (onDevices != null)
                  Icon(
                    _named
                        ? Icons.expand_more_rounded
                        : Icons.chevron_right_rounded,
                    size: 20,
                    color: m.muted,
                  ),
              ],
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
    );
    if (onDevices == null) {
      return Semantics(container: true, liveRegion: true, child: line);
    }
    return Row(
      children: [
        Expanded(
          child: MergeSemantics(
            child: Semantics(
              liveRegion: true,
              button: true,
              child: InkWell(
                onTap: () => unawaited(_open(context)),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: line,
                ),
              ),
            ),
          ),
        ),
        // Large letters need the room. Then it is only in the sheet.
        if (_named &&
            c.mayConnect &&
            MediaQuery.textScalerOf(context).scale(10) <= 14)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: () => unawaited(c.connect(c.shown!)),
              child: Text(t.connect),
            ),
          ),
      ],
    );
  }
}
