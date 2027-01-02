import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/mesh_theme.dart';
import '../phone.dart';
import 'map_kind.dart';

/// Opens a page outside of the app.
Future<void> openPage(Uri page) async {
  await launchUrl(page, mode: LaunchMode.externalApplication);
}

/// The buttons at the bottom: what the user keeps, and the round ones.
class MapButtons extends StatelessWidget {
  const MapButtons({
    required this.low,
    required this.searching,
    required this.threeD,
    required this.bearing,
    required this.onNorth,
    required this.on3d,
    required this.onKinds,
    required this.onOwn,
    required this.onRecords,
    this.side,
    super.key,
  });

  /// There is little room above, so they are side by side.
  final bool low;

  /// Still looking for the own place.
  final bool searching;

  /// Null while there is no map that could be shown in 3D.
  final bool? threeD;

  /// The direction at the top, in degrees.
  final double bearing;
  final VoidCallback onNorth, on3d, onKinds, onOwn;

  /// Null: no button, because its sheet is open beside the map.
  final VoidCallback? onRecords;

  /// For a phone held sideways: what is above and below "Records" on the left.
  /// The round buttons are on the right, below each other.
  final ({Widget above, Widget? below})? side;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final m = MeshColors.of(context);
    final records = onRecords == null
        ? null
        : OutlinedButton.icon(
            onPressed: onRecords,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(52, 52),
              backgroundColor: Theme.of(context).cardTheme.color,
              foregroundColor: m.heading,
              side: BorderSide(color: m.line),
            ),
            icon: const Icon(Icons.add_rounded, size: 24),
            // Large letters shrink here instead of breaking the word.
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(t.records, maxLines: 1, softWrap: false),
            ),
          );
    final round = Flex(
      direction: low && side == null ? Axis.horizontal : Axis.vertical,
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        if (threeD == true && (bearing % 360 - 180).abs() < 179)
          MapButton(
            t.northUp,
            onNorth,
            Transform.rotate(
              angle: -bearing * pi / 180,
              child: const Icon(Icons.navigation_rounded, size: 26),
            ),
          ),
        if (threeD case final on?)
          MapButton(
            on ? t.view2d : t.view3d,
            on3d,
            ExcludeSemantics(
              child: Text(
                on ? '2D' : '3D',
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        MapButton(
          t.mapType,
          onKinds,
          const Icon(Icons.layers_outlined, size: 26),
        ),
        MapButton(
          t.showOwn,
          onOwn,
          searching
              ? const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : const Icon(Icons.my_location_rounded, size: 26),
        ),
      ],
    );
    if (side case final side?) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            // The keyboard of a page above leaves nearly no height here. The
            // map stays free where nothing is.
            child: OverflowBox(
              maxHeight: double.infinity,
              alignment: Alignment.bottomLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  side.above,
                  if (records != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: records,
                    ),
                  if (side.below case final below?)
                    Padding(
                      padding: const EdgeInsets.only(left: 16, top: 8),
                      child: below,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          FittedBox(fit: BoxFit.scaleDown, child: round),
          const SizedBox(width: 16),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 12,
        children: [
          Flexible(child: records ?? const SizedBox.shrink()),
          round,
        ],
      ),
    );
  }
}

/// A round button on the map.
class MapButton extends StatelessWidget {
  const MapButton(this.name, this.onTap, this.icon, {super.key});
  final String name;
  final VoidCallback onTap;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final m = MeshColors.of(context);
    return IconButton(
      onPressed: onTap,
      tooltip: name,
      style: IconButton.styleFrom(
        fixedSize: const Size(52, 52),
        backgroundColor: Theme.of(context).cardTheme.color,
        foregroundColor: m.heading,
        side: BorderSide(color: m.line),
      ),
      icon: icon,
    );
  }
}

/// Where the map comes from: a small button that opens the list.
///
/// OpenStreetMap wants its name to be visible at first. It may go away after
/// five seconds or when the map is touched, if it can still be found. Here it
/// stays a little longer, because the start screen covers the beginning.
class MapCredit extends StatefulWidget {
  const MapCredit(
    this.kind,
    this.language, {
    required this.threeD,
    this.full = false,
    this.onSeen,
    super.key,
  });
  final MapKind kind;
  final String language;
  final bool threeD;

  /// With the names next to the button. Calls [onSeen] after a while.
  final bool full;
  final VoidCallback? onSeen;

  @override
  State<MapCredit> createState() => _MapCreditState();
}

class _MapCreditState extends State<MapCredit> {
  Timer? _timer;

  /// Nobody reads the names while the app is in the background.
  late final _life = AppLifecycleListener(
    onHide: () => _timer?.cancel(),
    onShow: _wait,
  );

  @override
  void initState() {
    super.initState();
    _life;
    _wait();
  }

  @override
  void didUpdateWidget(MapCredit old) {
    super.didUpdateWidget(old);
    if (widget.full != old.full || widget.kind != old.kind) _wait();
  }

  @override
  void dispose() {
    _life.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _wait() {
    _timer?.cancel();
    _timer = widget.full
        ? Timer(const Duration(seconds: 8), () => widget.onSeen?.call())
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final s = Theme.of(context);
    final text = switch (widget.kind) {
      MapKind.karida => t.creditKarida,
      MapKind.photo => t.creditPhoto,
      MapKind.gsi => t.creditGsi,
    };
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        button: true,
        label: widget.full ? null : t.mapSources,
        hint: widget.full ? t.mapSources : null,
        child: InkWell(
          onTap: () => _open(context, t),
          // Easier to hit than it looks.
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: s.cardTheme.color!.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 5,
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 18),
                    if (widget.full)
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Text(
                            text,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, L10n t) => showDialog<void>(
    context: context,
    builder: (x) => AlertDialog(
      title: Text(t.mapSources),
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (name, page) in sourcesOf(
              widget.kind,
              widget.language,
              threeD: widget.threeD,
            ))
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text(name),
                trailing: const Icon(Icons.open_in_new_rounded, size: 20),
                onTap: () => openPage(Uri.parse(page)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(x), child: Text(t.close)),
      ],
    ),
  );
}

/// A short note at the top of the map.
class MapNote extends StatelessWidget {
  const MapNote(this.text, {this.action, this.onTap, super.key});
  final String text;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final m = MeshColors.of(context);
    return Semantics(
      liveRegion: true,
      child: Material(
        color: Theme.of(context).cardTheme.color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: m.line),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 4, action == null ? 16 : 4, 4),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  text,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              if (action case final a?)
                TextButton(onPressed: onTap, child: Text(a)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Says why the own place cannot be shown, and where to change that.
Future<void> showLocationProblem(BuildContext context, {required bool off}) {
  final t = L10n.of(context);
  return showDialog<void>(
    context: context,
    builder: (x) => AlertDialog(
      title: Text(t.showOwn),
      content: Text(off ? t.ownOff : t.ownDenied),
      actions: [
        TextButton(onPressed: () => Navigator.pop(x), child: Text(t.close)),
        // The switch for the whole phone is not on the page of the app.
        if (!off)
          TextButton(
            onPressed: () {
              Navigator.pop(x);
              Phone.openSettings();
            },
            child: Text(t.openSettings),
          ),
      ],
    ),
  );
}
