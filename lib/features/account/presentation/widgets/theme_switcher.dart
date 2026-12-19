import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_theme_controller.dart';
import '../../../../core/theme/app_theme_scope.dart';
import '../../../../core/theme/app_typography.dart';

/// The theme picker: one small circle per look, split between the theme's
/// background and its main colour, with the name underneath.
class ThemeSwitcher extends StatelessWidget {
  const ThemeSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final AppThemeController controller = AppThemeScope.of(context);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double gap = 6;
        final int count = AppPalette.all.length;
        // All the looks on one row: the circle shrinks rather than wrapping.
        final double slot = (constraints.maxWidth - gap * (count - 1)) / count;
        final double circle = (slot - 14).clamp(28.0, 46.0);

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            for (final AppPalette palette in AppPalette.all)
              _ThemeCircle(
                palette: palette,
                isActive: palette.id == controller.current,
                size: circle,
                onTap: () => controller.select(palette.id),
              ),
          ],
        );
      },
    );
  }
}

class _ThemeCircle extends StatelessWidget {
  const _ThemeCircle({
    required this.palette,
    required this.isActive,
    required this.size,
    required this.onTap,
  });

  final AppPalette palette;
  final bool isActive;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + 14,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                height: size + 8,
                width: size + 8,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isActive ? palette.primary : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: CustomPaint(
                  size: Size(size, size),
                  painter: _SplitCirclePainter(
                    background: palette.background,
                    primary: palette.primary,
                    border: palette.border,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                palette.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  fontSize: 9.5,
                  color: isActive ? AppColors.accent : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A circle in two halves: the theme's page colour on top, its main colour
/// below, with a thin border so the light looks stay visible on a white card.
class _SplitCirclePainter extends CustomPainter {
  const _SplitCirclePainter({
    required this.background,
    required this.primary,
    required this.border,
  });

  final Color background;
  final Color primary;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint paint = Paint()..isAntiAlias = true;
    // Top half: the page colour.
    canvas.drawArc(rect, math.pi, math.pi, true, paint..color = background);
    // Bottom half: the main colour.
    canvas.drawArc(rect, 0, math.pi, true, paint..color = primary);
    // Hairline border around the whole circle.
    canvas.drawArc(
      rect.deflate(0.5),
      math.pi,
      math.pi,
      true,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = border,
    );
    canvas.drawArc(
      rect.deflate(0.5),
      0,
      math.pi,
      true,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = border,
    );
  }

  @override
  bool shouldRepaint(_SplitCirclePainter oldDelegate) =>
      oldDelegate.background != background ||
      oldDelegate.primary != primary ||
      oldDelegate.border != border;
}
