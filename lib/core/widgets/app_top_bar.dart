import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// The one app bar every screen uses: dark green, white title and round
/// translucent actions, matching the home header.
///
/// Screens must not build their own header.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    required this.title,
    this.leadingIcon,
    this.onLeading,
    this.trailingIcon,
    this.onTrailing,
    this.roundedBottom = true,
    super.key,
  });

  final String title;
  final IconData? leadingIcon;
  final VoidCallback? onLeading;
  final IconData? trailingIcon;
  final VoidCallback? onTrailing;

  /// False when a green hero continues right below the bar.
  final bool roundedBottom;

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.paddingOf(context).top;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: roundedBottom ? AppRadius.headerBottom : null,
      ),
      padding: EdgeInsets.only(top: topInset),
      child: SizedBox(
        height: AppSpacing.headerHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: Row(
            children: <Widget>[
              _BarAction(icon: leadingIcon, onPressed: onLeading),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTypography.cardTitle.copyWith(
                    fontSize: 16,
                    color: AppColors.textOnPrimary,
                  ),
                ),
              ),
              _BarAction(icon: trailingIcon, onPressed: onTrailing),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarAction extends StatelessWidget {
  const _BarAction({this.icon, this.onPressed});

  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    if (icon == null) {
      return const SizedBox(height: 40, width: 40);
    }
    return Material(
      color: AppColors.headerButton,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          height: 40,
          width: 40,
          child: Icon(icon, size: 18, color: AppColors.textOnPrimary),
        ),
      ),
    );
  }
}
