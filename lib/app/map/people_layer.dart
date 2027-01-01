import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:maplibre/maplibre.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'geo.dart';
import 'map_input.dart';
import 'mark_view.dart';
import 'waypoints/pin_view.dart';
import 'waypoints/waypoint_kinds.dart';

/// The people and waypoints on the map. Not the layer of the map package,
/// because that one hides everybody who is behind a mountain in 3D.
class PeopleLayer extends StatelessWidget {
  const PeopleLayer(this.input, {super.key});
  final MapInput input;

  /// Further away, the names of waypoints would only cover each other.
  static const _names = 12.0;

  /// From below to above: waypoints, then people, then what is selected. The
  /// newest ones come first in the lists, so they are on top.
  List<_Item> _items(L10n t, double zoom) {
    final all = [
      for (final p in input.pins.reversed)
        _pin(t, p, named: zoom >= _names, selected: p.id == input.selectedPin),
      for (final m in input.marks.reversed) _person(m),
    ];
    return [
      // Below the others, so that a person or waypoint at the same place can
      // still be tapped.
      if (input.found case (final at, final name)) _found(at, name),
      ...all.where((i) => !i.selected),
      ...all.where((i) => i.selected),
    ];
  }

  _Item _found(Spot at, String name) => _Item(
    const ValueKey('found'),
    at,
    middle: PinView.height(large: true),
    selected: true,
    // Nothing more to show. But the map below must not take the touch,
    // because it would close the place, or set a waypoint.
    onTap: () {},
    button: false,
    label: name,
    child: PinView.found(name: name),
  );

  _Item _person(Mark m) => _Item(
    ValueKey(m.num),
    m.at,
    middle: MarkView.middle,
    selected: m.num == input.selected,
    onTap: () => input.onMark(m.num),
    child: MarkView(m),
  );

  _Item _pin(L10n t, Pin p, {required bool named, required bool selected}) {
    final title = p.title(t);
    return _Item(
      ValueKey('pin ${p.id}'),
      p.at,
      middle: PinView.height(large: selected),
      selected: selected,
      label: p.label(t),
      onTap: input.onPin == null ? null : () => input.onPin!(p.id),
      child: PinView(
        p.kind,
        name: named || selected ? title : null,
        large: selected,
        team: p.team,
        plan: p.plan,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final map = MapController.maybeOf(context);
    final camera = CameraPosition.maybeOf(context);
    if (map == null || camera == null) return const SizedBox.shrink();
    final all = _items(L10n.of(context), camera.zoom);
    if (all.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        final spots = map.toScreenLocations([
          for (final i in all) Geographic(lon: i.at.lon, lat: i.at.lat),
        ]);
        final near = (Offset.zero & size).inflate(130);
        return Stack(
          // Else they are also drawn over the line above the map.
          clipBehavior: Clip.hardEdge,
          children: [
            for (final (n, i) in all.indexed)
              if (near.contains(spots[n]) &&
                  inFront(
                    i.at.lat,
                    i.at.lon,
                    lat: camera.center.lat,
                    lon: camera.center.lon,
                    zoom: camera.zoom,
                    bearing: camera.bearing,
                    pitch: camera.pitch,
                    distance:
                        size.height /
                        2 /
                        tan(camera.fieldOfView * degree2Radian / 2),
                  ))
                Positioned(
                  key: i.key,
                  left: spots[n].dx,
                  top: spots[n].dy - i.middle,
                  child: FractionalTranslation(
                    translation: const Offset(-0.5, 0),
                    child: _LetMapMove(
                      child: Semantics(
                        button: i.button && i.onTap != null,
                        selected: i.selected,
                        label: i.label,
                        excludeSemantics: i.label != null,
                        onTap: i.label == null || !i.button ? null : i.onTap,
                        child: _Press(onTap: i.onTap, child: i.child),
                      ),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

/// Also takes a slow press. Otherwise the map below would get it, and set a
/// new waypoint there. A little faster than the map, which waits 500 ms.
class _Press extends StatelessWidget {
  const _Press({required this.onTap, required this.child});
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    gestures: onTap == null
        ? const {}
        : {
            TapGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                  TapGestureRecognizer.new,
                  (r) => r.onTap = onTap,
                ),
            LongPressGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<
                  LongPressGestureRecognizer
                >(
                  () => LongPressGestureRecognizer(
                    duration: const Duration(milliseconds: 400),
                  ),
                  (r) => r.onLongPress = onTap,
                ),
          },
    child: child,
  );
}

/// Something that stands on the map.
class _Item {
  const _Item(
    this.key,
    this.at, {
    required this.middle,
    required this.selected,
    required this.onTap,
    required this.child,
    this.label,
    this.button = true,
  });
  final Key key;
  final Spot at;

  /// How far the place is below the upper edge of [child].
  final double middle;
  final bool selected;

  /// Read aloud instead of the texts in [child].
  final String? label;
  final VoidCallback? onTap;

  /// Read aloud as something to tap.
  final bool button;
  final Widget child;
}

/// A tilted map also gives a point on the screen for places behind the
/// viewer. [distance] is how far the viewer is from the middle, in points.
bool inFront(
  double toLat,
  double toLon, {
  required double lat,
  required double lon,
  required double zoom,
  required double bearing,
  required double pitch,
  required double distance,
}) {
  final world = 512 * pow(2, zoom);
  final east = (toLon - lon) / 360 * world;
  double y(double lat) => log(tan(pi / 4 + lat * degree2Radian / 2)) / 2 / pi;
  final north = (y(toLat) - y(lat)) * world;
  final b = bearing * degree2Radian;
  final ahead = east * sin(b) + north * cos(b);
  return distance + ahead * sin(pitch * degree2Radian) > distance * 0.1;
}

/// A tap goes to the person. The map below gets the touch as well, so that it
/// can be moved from here.
class _LetMapMove extends SingleChildRenderObjectWidget {
  const _LetMapMove({required super.child});

  @override
  RenderProxyBox createRenderObject(BuildContext context) =>
      _RenderLetMapMove();
}

class _RenderLetMapMove extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    super.hitTest(result, position: position);
    return false;
  }
}
