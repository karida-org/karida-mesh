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

/// The round buttons at the bottom right.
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

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(right: 16, bottom: 4),
        child: Flex(
          direction: low ? Axis.horizontal : Axis.vertical,
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            if (threeD == true && (bearing % 360 - 180).abs() < 179)
              _button(
                context,
                t.northUp,
                onNorth,
                Transform.rotate(
                  angle: -bearing * pi / 180,
                  child: const Icon(Icons.navigation_rounded, size: 26),
                ),
              ),
            if (threeD case final on?)
              _button(
                context,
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
            _button(
              context,
              t.mapType,
              onKinds,
              const Icon(Icons.layers_outlined, size: 26),
            ),
            _button(
              context,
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
        ),
      ),
    );
  }

  static Widget _button(
    BuildContext context,
    String name,
    VoidCallback onTap,
    Widget icon,
  ) {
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

/// Where the map comes from. The licences want it to be always visible.
class MapCredit extends StatelessWidget {
  const MapCredit(this.kind, this.language, {required this.threeD, super.key});
  final MapKind kind;
  final String language;
  final bool threeD;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final s = Theme.of(context);
    final text = switch (kind) {
      MapKind.karida => t.creditKarida,
      MapKind.photo => t.creditPhoto,
      MapKind.gsi => t.creditGsi,
    };
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        button: true,
        hint: t.mapSources,
        child: InkWell(
          onTap: () => _open(context, t),
          // Easier to hit than the small text looks.
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: s.cardTheme.color!.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 5, 10, 5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 5,
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 18),
                    Flexible(
                      child: Text(text, style: const TextStyle(fontSize: 12)),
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
              kind,
              language,
              threeD: threeD,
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
