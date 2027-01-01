import 'package:maplibre/maplibre.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/karida_colors.dart';
import 'geo.dart';

/// A square in the middle of the map. It has the same size in the real world,
/// however close the map is.
class FrameLayer extends StatelessWidget {
  const FrameLayer(this.metres, {super.key});
  final double metres;

  @override
  Widget build(BuildContext context) {
    final camera = CameraPosition.maybeOf(context);
    if (camera == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _Frame(pointsFor(metres, camera.center.lat, camera.zoom)),
      ),
    );
  }
}

class _Frame extends CustomPainter {
  const _Frame(this.side);
  final double side;

  @override
  void paint(Canvas canvas, Size size) {
    final inside = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: side,
      height: side,
    );
    canvas
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addRect(inside),
        Paint()..color = const Color(0x73000000),
      )
      ..drawRect(
        inside,
        Paint()
          ..color = KaridaLightColors.action
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
  }

  @override
  bool shouldRepaint(_Frame old) => old.side != side;
}
