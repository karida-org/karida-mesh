import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../theme/karida_colors.dart';
import 'map_input.dart';

/// A round letter with the name below. The middle of the round part is
/// [middle] points below the upper edge.
abstract final class MarkPicture {
  static const _round = 46.0, _gap = 2.0, _edge = 3.0;
  static const middle = _edge + _round / 2;

  // The same on every phone: the map has no dark colours.
  static const _paper = KaridaLightColors.surface;

  static Future<Uint8List> draw(
    Mark mark, {
    required double pixels,
    required TextScaler scaler,
  }) async {
    final label = _text(
      mark.text,
      scaler.clamp(maxScaleFactor: 1.6).scale(14),
      mark.old ? KaridaLightColors.muted : KaridaLightColors.ink,
      FontWeight.w500,
      maxWidth: 200,
    );
    final letter = _text(mark.letter, 21, _paper, FontWeight.w700);
    final pill = Size(label.width + 20, label.height + 4);
    final size = Size(
      (pill.width > _round ? pill.width : _round) + 2 * _edge,
      _round + _gap + pill.height + 2 * _edge,
    );
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(pixels);
    final centre = Offset(size.width / 2, middle);
    canvas
      ..drawCircle(centre, _round / 2, Paint()..color = _paper)
      ..drawCircle(
        centre,
        _round / 2 - 3,
        Paint()
          ..color = mark.old ? const Color(0xFF66719B) : KaridaLightColors.sky,
      );
    letter.paint(canvas, centre - Offset(letter.width / 2, letter.height / 2));
    final box = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        (size.width - pill.width) / 2,
        _edge + _round + _gap,
        pill.width,
        pill.height,
      ),
      Radius.circular(pill.height / 2),
    );
    canvas.drawRRect(box, Paint()..color = _paper);
    if (mark.old) _dashes(canvas, box);
    label.paint(canvas, box.outerRect.topLeft + const Offset(10, 2));
    letter.dispose();
    label.dispose();
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (size.width * pixels).ceil(),
      (size.height * pixels).ceil(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    return data!.buffer.asUint8List();
  }

  static void _dashes(Canvas canvas, RRect box) {
    final paint = Paint()
      ..color = KaridaLightColors.controlLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final m in (Path()..addRRect(box)).computeMetrics()) {
      for (var at = 0.0; at < m.length; at += 7) {
        canvas.drawPath(m.extractPath(at, at + 4), paint);
      }
    }
  }

  static TextPainter _text(
    String text,
    double size,
    Color color,
    FontWeight weight, {
    double maxWidth = double.infinity,
  }) => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(fontSize: size, color: color, fontWeight: weight),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);
}
