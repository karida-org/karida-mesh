import 'package:material_ui/material_ui.dart';

import 'mark_paths.dart';

/// The Karida mark while it is drawn: seeds, a line that joins them, the
/// bean, the signal. Everything runs from 0 to 1.
class MarkPainter extends CustomPainter {
  const MarkPainter({
    required this.seeds,
    required this.line,
    required this.lineShown,
    required this.bean,
    required this.signal,
    required this.leaf,
    required this.sky,
  });

  /// How large each seed is, 1 is normal.
  final List<double> seeds;
  final double line, lineShown, bean, signal;
  final Color leaf, sky;

  static final _bean = readPath(MarkPaths.bean)
    ..fillType = PathFillType.evenOdd;
  static final _centre = readPath(MarkPaths.beanCentre);
  static final _waves = [for (final p in MarkPaths.waves) readPath(p)];
  static final _seeds = [for (final p in MarkPaths.seeds) readPath(p)];
  static final _line = readPath(MarkPaths.line);

  /// The signal grows from here, about where the bean begins.
  static const _source = Offset(225, 330);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / MarkPaths.size);
    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [leaf, sky],
        transform: const _Tilt(),
      ).createShader(Offset.zero & const Size.square(MarkPaths.size));

    if (bean >= 1) {
      canvas.drawPath(_bean, fill);
    } else if (bean > 0) {
      // A thick pen follows the middle of the line and shows the shape.
      canvas
        ..save()
        ..clipPath(_bean)
        ..drawPath(
          _part(_centre, bean),
          Paint()
            ..shader = fill.shader
            ..style = PaintingStyle.stroke
            ..strokeWidth = 78
            ..strokeJoin = StrokeJoin.round,
        )
        ..restore();
    }
    if (signal > 0) {
      canvas
        ..save()
        ..clipPath(
          Path()
            ..addOval(Rect.fromCircle(center: _source, radius: 345 * signal)),
        );
      for (final w in _waves) {
        canvas.drawPath(w, fill);
      }
      canvas.restore();
    }
    if (line > 0 && lineShown > 0) {
      canvas
        ..saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, lineShown))
        ..drawPath(
          _part(_line, line),
          Paint()
            ..shader = fill.shader
            ..style = PaintingStyle.stroke
            ..strokeWidth = 15,
        )
        ..restore();
    }
    for (final (i, s) in _seeds.indexed) {
      final c = s.getBounds().center;
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..scale(seeds[i])
        ..translate(-c.dx, -c.dy)
        ..drawPath(s, fill)
        ..restore();
    }
    canvas.restore();
  }

  static Path _part(Path p, double t) {
    final out = Path();
    for (final m in p.computeMetrics()) {
      out.addPath(m.extractPath(0, m.length * t), Offset.zero);
    }
    return out;
  }

  /// Reads the few SVG commands the mark needs: M, L, C, c and Z.
  static Path readPath(String d) {
    final parts = RegExp(r'[A-Za-z]|-?\d*\.?\d+')
        .allMatches(d)
        .map((m) => m[0]!)
        .toList();
    final p = Path();
    var at = Offset.zero, first = Offset.zero, command = 'M', i = 0;
    Offset next() => Offset(double.parse(parts[i++]), double.parse(parts[i++]));
    while (i < parts.length) {
      if (RegExp('[A-Za-z]').hasMatch(parts[i])) command = parts[i++];
      switch (command) {
        case 'M':
          first = at = next();
          p.moveTo(at.dx, at.dy);
          command = 'L';
        case 'L':
          at = next();
          p.lineTo(at.dx, at.dy);
        case 'C' || 'c':
          final from = command == 'c' ? at : Offset.zero;
          final (a, b, c) = (next() + from, next() + from, next() + from);
          p.cubicTo(a.dx, a.dy, b.dx, b.dy, c.dx, c.dy);
          at = c;
        case 'Z' || 'z':
          p.close();
          at = first;
        default:
          throw FormatException('Not known: $command');
      }
    }
    return p;
  }

  @override
  bool shouldRepaint(MarkPainter old) => true;
}

/// The brand's gradient is not quite upright.
class _Tilt extends GradientTransform {
  const _Tilt();

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      // From (320, 640)-(320, 0) to (370, 596)-(295, 33).
      Matrix4.translationValues(369.99, 595.99, 0)
        ..rotateZ(-0.1322)
        ..scaleByDouble(0.8866, 0.8866, 1, 1)
        ..translateByDouble(-320, -640, 0, 1);
}
