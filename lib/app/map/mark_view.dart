import 'package:material_ui/material_ui.dart';

import '../../theme/karida_colors.dart';
import 'map_input.dart';

/// A round letter with the name below. The middle of the round part is
/// [middle] points below the upper edge.
class MarkView extends StatelessWidget {
  const MarkView(this.mark, {super.key});
  final Mark mark;

  static const _round = 46.0;
  static const middle = _round / 2;

  // The same on every phone: the map has no dark colours.
  static const _paper = KaridaLightColors.surface;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 2,
    children: [
      Container(
        width: _round,
        height: _round,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: mark.old ? const Color(0xFF66719B) : KaridaLightColors.sky,
          border: Border.all(color: _paper, width: 3),
        ),
        child: ExcludeSemantics(
          child: Text(
            mark.letter,
            textScaler: TextScaler.noScaling,
            style: const TextStyle(
              fontSize: 21,
              height: 1,
              color: _paper,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      CustomPaint(
        foregroundPainter: mark.old ? const _Dashes() : null,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 220),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: const ShapeDecoration(
            color: _paper,
            shape: StadiumBorder(),
          ),
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.6,
            child: DefaultTextStyle.merge(
              maxLines: 1,
              style: TextStyle(
                fontSize: 14,
                color: mark.old
                    ? KaridaLightColors.muted
                    : KaridaLightColors.ink,
                fontWeight: FontWeight.w500,
              ),
              // A long name is cut, but never the age.
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Flexible(
                    child: Text(mark.name, overflow: TextOverflow.ellipsis),
                  ),
                  if (mark.age case final age?) Text(age),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// The edge of an old position.
class _Dashes extends CustomPainter {
  const _Dashes();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = KaridaLightColors.controlLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final edge = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(size.height / 2),
        ),
      );
    for (final m in edge.computeMetrics()) {
      for (var at = 0.0; at < m.length; at += 7) {
        canvas.drawPath(m.extractPath(at, at + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => false;
}
