import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:maplibre/maplibre.dart';
import 'package:material_ui/material_ui.dart';

import 'map_input.dart';
import 'mark_view.dart';

/// The people on the map. Not the layer of the map package, because that one
/// hides everybody who is behind a mountain in 3D.
class PeopleLayer extends StatelessWidget {
  const PeopleLayer(
    this.marks, {
    required this.selected,
    required this.onMark,
    super.key,
  });

  /// The newest positions first.
  final List<Mark> marks;
  final int? selected;
  final void Function(int num) onMark;

  @override
  Widget build(BuildContext context) {
    final map = MapController.maybeOf(context);
    final camera = CameraPosition.maybeOf(context);
    if (map == null || camera == null || marks.isEmpty) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        // The last one is on top.
        final all = [
          for (final m in marks.reversed)
            if (m.num != selected) m,
          for (final m in marks)
            if (m.num == selected) m,
        ];
        final spots = map.toScreenLocations([
          for (final m in all) Geographic(lon: m.at.lon, lat: m.at.lat),
        ]);
        final near = (Offset.zero & size).inflate(130);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (i, m) in all.indexed)
              if (near.contains(spots[i]) &&
                  inFront(
                    m.at.lat,
                    m.at.lon,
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
                  key: ValueKey(m.num),
                  left: spots[i].dx,
                  top: spots[i].dy - MarkView.middle,
                  child: FractionalTranslation(
                    translation: const Offset(-0.5, 0),
                    child: _LetMapMove(
                      child: Semantics(
                        button: true,
                        selected: m.num == selected,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onMark(m.num),
                          child: MarkView(m),
                        ),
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
