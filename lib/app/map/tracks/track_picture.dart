import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../theme/mesh_theme.dart';
import '../geo.dart';
import 'track_shape.dart';

/// The line of a track without a map, to tell tracks apart in a list.
class TrackPicture extends StatelessWidget {
  const TrackPicture(this.shape, {super.key});
  final TrackShape shape;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 64,
      height: 64,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: MeshColors.of(context).skyTint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: CustomPaint(
        painter: _Line(shape, Theme.of(context).colorScheme.primary),
      ),
    ),
  );
}

class _Line extends CustomPainter {
  const _Line(this.shape, this.color);
  final TrackShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final all = shape.all;
    if (all.isEmpty) return;
    final lats = all.map((s) => s.lat), lons = all.map((s) => s.lon);
    final middle = Spot(
      (lats.reduce(min) + lats.reduce(max)) / 2,
      (lons.reduce(min) + lons.reduce(max)) / 2,
    );
    // East and west are closer together the further north it is.
    final narrow = cos(middle.lat * pi / 180);
    final longest = max(
      lats.reduce(max) - lats.reduce(min),
      (lons.reduce(max) - lons.reduce(min)) * narrow,
    );
    // Not more than about 20 metres in the whole picture.
    final scale = size.shortestSide / max(longest, 0.0002);
    Offset at(Spot s) => size.center(
      Offset(
        (s.lon - middle.lon) * narrow * scale,
        (middle.lat - s.lat) * scale,
      ),
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final part in shape.parts) {
      final path = Path()..moveTo(at(part.first).dx, at(part.first).dy);
      for (final s in part) {
        path.lineTo(at(s).dx, at(s).dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_Line old) => old.shape != shape || old.color != color;
}
