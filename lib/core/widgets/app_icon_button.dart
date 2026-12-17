import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Bordered rounded-square button used in the screen headers.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    this.onPressed,
    this.size = AppSpacing.iconButtonSize,
    this.background = AppColors.surface,
    this.foreground = AppColors.textPrimary,
    this.border = AppColors.border,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final Color background;
  final Color foreground;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppRadius.field),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.field),
        child: Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.field),
            border: border == null ? null : Border.all(color: border!),
          ),
          child: Icon(icon, size: 20, color: foreground),
        ),
      ),
    );
  }
}

/// Circular translucent button used inside the green headers (bell, close).
class AppRoundIconButton extends StatelessWidget {
  const AppRoundIconButton({
    required this.icon,
    this.onPressed,
    this.size = 40,
    this.background = AppColors.headerButton,
    this.foreground = AppColors.textOnPrimary,
    this.border,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final Color background;
  final Color foreground;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: border == null ? null : Border.all(color: border!),
          ),
          child: Icon(icon, size: 18, color: foreground),
        ),
      ),
    );
  }
}
