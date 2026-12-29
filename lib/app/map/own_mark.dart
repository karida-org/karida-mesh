import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:maplibre/maplibre.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/karida_colors.dart';

const _green = KaridaLightColors.action;

/// The own place without a direction.
const ownDot = UserLocationStyle(color: _green, showHeading: false);

/// The dot with a cone that shows where the phone points. The one of the map
/// package is too small and pale to be seen in the sun.
Future<UserLocationStyle> ownCone({required bool wide}) async =>
    UserLocationStyle(
      color: _green,
      icon: MarkerIcon.bytes(await _draw(wide ? 100 : 60), pixelRatio: _sharp),
    );

const _sharp = 3.0;

/// It points up. The middle of the picture is the own place.
Future<Uint8List> _draw(double degrees) async {
  const half = 60.0, pixels = 2 * half * _sharp;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(_sharp)
    ..translate(half, half);
  final round = Rect.fromCircle(center: Offset.zero, radius: half - 2);
  final cone = Path()
    ..moveTo(0, 0)
    ..arcTo(round, -pi / 2 - degrees * pi / 360, degrees * pi / 180, false)
    ..close();
  Shader fade(Color c, double from, double to) => RadialGradient(
    colors: [
      c.withValues(alpha: from),
      c.withValues(alpha: to),
    ],
  ).createShader(round);
  canvas
    ..drawPath(cone, Paint()..shader = fade(_green, 0.8, 0.15))
    // Also to be seen on a dark photo.
    ..drawPath(
      cone,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = fade(Colors.white, 1, 0.4),
    )
    ..drawCircle(Offset.zero, 10, Paint()..color = Colors.white)
    ..drawCircle(Offset.zero, 8, Paint()..color = _green);
  final picture = recorder.endRecording();
  final image = await picture.toImage(pixels.toInt(), pixels.toInt());
  picture.dispose();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return Uint8List.sublistView(bytes!);
}
