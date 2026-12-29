import 'package:material_ui/material_ui.dart';

import '../../../data/waypoint.dart';
import '../../../theme/karida_colors.dart';
import 'waypoint_kinds.dart';

/// A waypoint on the map: a white pin with a green edge. Its tip is [height]
/// points below the upper edge, with the name under it.
class PinView extends StatelessWidget {
  const PinView(this.kind, {this.name, this.large = false, super.key});
  final WaypointKind kind;

  /// Null: only the pin.
  final String? name;
  final bool large;

  static double height({required bool large}) => large ? 58 : 46;

  // The same on every phone: the map has no dark colours.
  static const _paper = KaridaLightColors.surface;

  @override
  Widget build(BuildContext context) {
    final high = height(large: large);
    final wide = high * 0.78;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        CustomPaint(
          painter: const _Pin(),
          child: SizedBox(
            width: wide,
            height: high,
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox.square(
                dimension: wide,
                child: Icon(
                  kind.icon,
                  size: wide * 0.58,
                  color: KaridaLightColors.action,
                ),
              ),
            ),
          ),
        ),
        if (name case final name?)
          Container(
            constraints: const BoxConstraints(maxWidth: 160),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: const ShapeDecoration(
              color: _paper,
              shape: StadiumBorder(),
            ),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.6,
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: large ? 16 : 14,
                  color: KaridaLightColors.ink,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Pin extends CustomPainter {
  const _Pin();

  @override
  void paint(Canvas canvas, Size size) {
    const edge = 3.0;
    final r = size.width / 2 - edge / 2;
    final centre = Offset(size.width / 2, size.width / 2);
    final tip = Offset(size.width / 2, size.height - edge / 2);
    // From the round part straight to the tip.
    final shape = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(centre.dx - r * 0.86, centre.dy + r * 0.5)
      ..arcToPoint(
        Offset(centre.dx + r * 0.86, centre.dy + r * 0.5),
        radius: Radius.circular(r),
        largeArc: true,
      )
      ..close();
    canvas
      ..drawPath(shape, Paint()..color = KaridaLightColors.surface)
      ..drawPath(
        shape,
        Paint()
          ..color = KaridaLightColors.action
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = edge,
      );
  }

  @override
  bool shouldRepaint(_Pin old) => false;
}
