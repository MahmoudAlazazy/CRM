import 'package:material_ui/material_ui.dart';

import '../strings/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// The Sakna mark: a domed building outline.
class BrandMark extends StatelessWidget {
  BrandMark({
    this.size = 40,
    this.color,
    super.key,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      width: size,
      child: CustomPaint(
        painter: _BrandMarkPainter(color ?? AppColors.textOnPrimary),
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double w = size.width;
    final double h = size.height;

    final Path outer = Path()
      ..moveTo(w * 0.08, h * 0.99)
      ..lineTo(w * 0.08, h * 0.40)
      ..quadraticBezierTo(w * 0.5, -h * 0.02, w * 0.92, h * 0.40)
      ..lineTo(w * 0.92, h * 0.99);
    canvas.drawPath(outer, stroke);

    final Path door = Path()
      ..moveTo(w * 0.36, h * 0.99)
      ..lineTo(w * 0.36, h * 0.70)
      ..quadraticBezierTo(w * 0.5, h * 0.58, w * 0.64, h * 0.70)
      ..lineTo(w * 0.64, h * 0.99);
    canvas.drawPath(door, stroke);
  }

  @override
  bool shouldRepaint(covariant _BrandMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Brand mark + name + tagline, as shown on the login and home headers.
class BrandLockup extends StatelessWidget {
  const BrandLockup({this.markSize = 42, super.key});

  final double markSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        BrandMark(size: markSize),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              AppStrings.brandName,
              style: AppTypography.screenTitle.copyWith(
                fontSize: 20,
                color: AppColors.textOnPrimary,
              ),
            ),
            Text(
              AppStrings.brandTagline,
              style: AppTypography.caption.copyWith(
                fontSize: 10,
                color: AppColors.textOnPrimaryMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
