import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Illustrative QR pattern for the WhatsApp linking step.
///
/// It is drawn from a fixed seed so it looks like a real code without
/// encoding anything.
class QrPattern extends StatelessWidget {
  const QrPattern({this.size = 124, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      width: size,
      child: const CustomPaint(painter: _QrPainter()),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter();

  static const int _modules = 25;
  static const int _seed = 20261217;

  @override
  void paint(Canvas canvas, Size size) {
    final double cell = size.width / _modules;
    final Paint ink = Paint()..color = AppColors.primary;

    bool inFinder(int x, int y) {
      bool block(int originX, int originY) =>
          x >= originX && x < originX + 8 && y >= originY && y < originY + 8;
      return block(0, 0) || block(_modules - 8, 0) || block(0, _modules - 8);
    }

    int state = _seed;
    for (int y = 0; y < _modules; y++) {
      for (int x = 0; x < _modules; x++) {
        state = (state * 1103515245 + 12345) & 0x7FFFFFFF;
        if (inFinder(x, y)) {
          continue;
        }
        if ((state >> 13) % 3 != 0) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), ink);
        }
      }
    }

    void finder(int originX, int originY) {
      final Paint ring = Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell;
      canvas.drawRect(
        Rect.fromLTWH(
          originX * cell,
          originY * cell,
          cell * 7,
          cell * 7,
        ).deflate(cell / 2),
        ring,
      );
      canvas.drawRect(
        Rect.fromLTWH(
          (originX + 2) * cell,
          (originY + 2) * cell,
          cell * 3,
          cell * 3,
        ),
        ink,
      );
    }

    finder(0, 0);
    finder(_modules - 7, 0);
    finder(0, _modules - 7);
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) => false;
}
