import 'package:material_ui/material_ui.dart';

import '../../../data/waypoint.dart';
import '../../../theme/karida_colors.dart';
import 'waypoint_kinds.dart';

/// A waypoint on the map: a white pin with a green edge. Its tip is [height]
/// points below the upper edge, with the name under it. One that the team has
/// too is green all over, and so is [PinView.found]: a place somebody searched
/// for, which is not kept. The point of a plan has a blue edge.
class PinView extends StatelessWidget {
  const PinView(
    WaypointKind this.kind, {
    this.name,
    this.large = false,
    this.team = false,
    this.plan = false,
    super.key,
  });
  const PinView.found({required String this.name, super.key})
    : kind = null,
      large = true,
      team = false,
      plan = false;

  /// Null: a place somebody searched for.
  final WaypointKind? kind;

  /// Null: only the pin.
  final String? name;
  final bool large;

  /// The team has it too.
  final bool team;
  final bool plan;
  bool get _full => team || kind == null;

  Color get _color =>
      plan && !_full ? KaridaLightColors.heading : KaridaLightColors.action;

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
          painter: _Pin(
            _full ? KaridaLightColors.action : KaridaLightColors.surface,
            _color,
          ),
          child: SizedBox(
            width: wide,
            height: high,
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox.square(
                dimension: wide,
                child: Icon(
                  kind?.icon ?? Icons.search_rounded,
                  size: wide * 0.58,
                  color: _full ? KaridaLightColors.onAction : _color,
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
  const _Pin(this.fill, this.line);
  final Color fill, line;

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
      ..drawPath(shape, Paint()..color = fill)
      ..drawPath(
        shape,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = edge,
      );
  }

  @override
  bool shouldRepaint(_Pin old) => fill != old.fill || line != old.line;
}
