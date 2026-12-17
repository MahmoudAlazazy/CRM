import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'building_pattern.dart';

/// Green page header used by every inner screen.
///
/// Same construction as the home header: brand lockup, faint architectural
/// pattern and a curved bottom edge. [actions] sit at the start edge (the
/// right in Arabic), the brand stays at the far end, exactly like home.
class AppPageHero extends StatelessWidget {
  const AppPageHero({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.actions = const <Widget>[],
    super.key,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  /// Round buttons shown at the start edge, e.g. back and notifications.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.paddingOf(context).top;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadius.headerBottom,
      ),
      child: Stack(
        children: <Widget>[
          const Positioned(
            left: 0,
            bottom: 0,
            child: BuildingPattern(size: Size(196, 138)),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.page,
              topInset + AppSpacing.xs,
              AppSpacing.page,
              22,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    for (final Widget action in actions) ...<Widget>[
                      action,
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    const Spacer(),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  eyebrow,
                  textAlign: TextAlign.start,
                  style: AppTypography.eyebrow.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  textAlign: TextAlign.start,
                  style: AppTypography.heroTitle,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.start,
                  style: AppTypography.bodyOnPrimary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
