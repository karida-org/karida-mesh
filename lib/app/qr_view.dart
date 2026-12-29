import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

/// Always black on white: many scanners cannot read other colours.
class QrView extends StatelessWidget {
  const QrView(this.data, {required this.label, super.key});
  final String data;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    image: true,
    child: AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(painter: _QrPainter(data)),
    ),
  );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data)
    : _image = QrImage(QrCode(payload: QrPayload.fromString(data)));
  final String data;
  final QrImage _image;

  /// The empty border the standard asks for.
  static const _border = 4;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final n = _image.moduleCount;
    final d = size.width / (n + 2 * _border);
    final black = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (!_image.isDark(y, x)) continue;
        canvas.drawRect(
          Rect.fromLTWH((x + _border) * d, (y + _border) * d, d, d),
          black,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.data != data;
}
