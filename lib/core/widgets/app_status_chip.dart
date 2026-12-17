import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Small tinted pill used for lead stages and header statuses.
class AppStatusChip extends StatelessWidget {
  const AppStatusChip({
    required this.label,
    required this.background,
    required this.foreground,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    super.key,
  });

  final String label;
  final Color background;
  final Color foreground;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: AppTypography.chip.copyWith(color: foreground)),
    );
  }
}

/// Rounded square avatar that carries the lead's initial.
class AppInitialAvatar extends StatelessWidget {
  const AppInitialAvatar({
    required this.initial,
    required this.background,
    required this.foreground,
    this.size = AppSpacing.avatarSize,
    this.radius = AppRadius.avatar,
    this.border,
    super.key,
  });

  final String initial;
  final Color background;
  final Color foreground;
  final double size;
  final double radius;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
        border: border,
      ),
      child: Text(
        initial,
        style: AppTypography.cardTitle.copyWith(
          fontSize: size * 0.42,
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
