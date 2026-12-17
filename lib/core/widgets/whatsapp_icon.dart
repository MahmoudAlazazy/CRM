import 'package:material_ui/material_ui.dart';

/// Minimal WhatsApp mark: speech bubble outline with a handset inside.
class WhatsAppIcon extends StatelessWidget {
  const WhatsAppIcon({
    this.size = 17,
    this.color = const Color(0xFF105A4B),
    super.key,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      width: size,
      child: CustomPaint(painter: _WhatsAppPainter(color)),
    );
  }
}

class _WhatsAppPainter extends CustomPainter {
  const _WhatsAppPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Rect bubble = Rect.fromCircle(
      center: Offset(w * 0.52, h * 0.48),
      radius: w * 0.44,
    );
    final Path outline = Path()
      ..addArc(bubble, -0.45, 5.9)
      ..lineTo(w * 0.1, h * 0.98)
      ..close();
    canvas.drawPath(outline, stroke);

    final Path handset = Path()
      ..moveTo(w * 0.36, h * 0.34)
      ..quadraticBezierTo(w * 0.34, h * 0.62, w * 0.66, h * 0.68);
    canvas.drawPath(handset, stroke);

    final Paint dot = Paint()..color = color;
    canvas.drawCircle(Offset(w * 0.36, h * 0.34), w * 0.07, dot);
    canvas.drawCircle(Offset(w * 0.66, h * 0.68), w * 0.07, dot);
  }

  @override
  bool shouldRepaint(covariant _WhatsAppPainter oldDelegate) =>
      oldDelegate.color != color;
}
