import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Decorative line-art skyline that sits inside the green headers.
///
/// It is drawn, not shipped as an image, so it stays crisp at any size.
class BuildingPattern extends StatelessWidget {
  const BuildingPattern({required this.size, super.key});

  final Size size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size.height,
      width: size.width,
      child: const CustomPaint(painter: _BuildingPatternPainter()),
    );
  }
}

class _BuildingPatternPainter extends CustomPainter {
  const _BuildingPatternPainter();

  static const List<_Building> _buildings = <_Building>[
    _Building(
      centerX: 0.13,
      apexY: 0.44,
      halfWidth: 0.115,
      innerDoor: 0.30,
      innerDoorTop: 0.74,
    ),
    _Building(
      centerX: 0.44,
      apexY: 0.02,
      halfWidth: 0.215,
      innerDoor: 0.26,
      innerDoorTop: 0.62,
    ),
    _Building(
      centerX: 0.82,
      apexY: 0.40,
      halfWidth: 0.135,
      innerDoor: 0.28,
      innerDoorTop: 0.72,
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..color = AppColors.illustrationLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Paint dot = Paint()..color = AppColors.gold.withValues(alpha: 0.75);

    for (final _Building building in _buildings) {
      _paintBuilding(canvas, size, building, line);
      canvas.drawCircle(
        Offset(size.width * building.centerX, size.height * building.apexY),
        2.6,
        dot,
      );
    }
  }

  void _paintBuilding(
    Canvas canvas,
    Size size,
    _Building building,
    Paint line,
  ) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w * building.centerX;
    final double apexY = h * building.apexY;
    final double halfWidth = w * building.halfWidth;
    final double shoulderY = apexY + halfWidth * 0.62;

    final Path outline = Path()
      ..moveTo(cx - halfWidth, h)
      ..lineTo(cx - halfWidth, shoulderY)
      ..lineTo(cx, apexY)
      ..lineTo(cx + halfWidth, shoulderY)
      ..lineTo(cx + halfWidth, h);
    canvas.drawPath(outline, line);

    final double inset = halfWidth * 0.26;
    final Path inner = Path()
      ..moveTo(cx - halfWidth + inset, h)
      ..lineTo(cx - halfWidth + inset, shoulderY + inset * 0.9)
      ..lineTo(cx, apexY + inset * 1.9)
      ..lineTo(cx + halfWidth - inset, shoulderY + inset * 0.9)
      ..lineTo(cx + halfWidth - inset, h);
    canvas.drawPath(inner, line);

    final double doorHalf = halfWidth * building.innerDoor;
    final double doorTop = h * building.innerDoorTop;
    final Path door = Path()
      ..moveTo(cx - doorHalf, h)
      ..lineTo(cx - doorHalf, doorTop + doorHalf * 0.8)
      ..quadraticBezierTo(
        cx,
        doorTop - doorHalf * 0.25,
        cx + doorHalf,
        doorTop + doorHalf * 0.8,
      )
      ..lineTo(cx + doorHalf, h);
    canvas.drawPath(door, line);

    final Paint dash = Paint()
      ..color = AppColors.illustrationLine
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    double y = apexY + 4;
    while (y < h) {
      canvas.drawLine(Offset(cx, y), Offset(cx, y + 4), dash);
      y += 9;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Building {
  const _Building({
    required this.centerX,
    required this.apexY,
    required this.halfWidth,
    required this.innerDoor,
    required this.innerDoorTop,
  });

  final double centerX;
  final double apexY;
  final double halfWidth;
  final double innerDoor;
  final double innerDoorTop;
}
