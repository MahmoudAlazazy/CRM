import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/home_overview.dart';

/// Mint card with the monthly target and its progress bar.
class MonthlyGoalCard extends StatelessWidget {
  const MonthlyGoalCard({required this.goal, super.key});

  final MonthlyGoal goal;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.mint,
      shadows: AppShadows.none,
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                height: 38,
                width: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.mintTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.gps_fixed_rounded,
                  size: 19,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(goal.title, style: AppTypography.cardTitle),
                    const SizedBox(height: 1),
                    Text(goal.subtitle, style: AppTypography.caption),
                  ],
                ),
              ),
              Text(
                goal.percentLabel,
                style: AppTypography.metricSmall.copyWith(
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _GoalProgressBar(progress: goal.progress),
        ],
      ),
    );
  }
}

class _GoalProgressBar extends StatelessWidget {
  const _GoalProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        return Stack(
          children: <Widget>[
            Container(
              height: AppSpacing.progressBarHeight,
              decoration: BoxDecoration(
                color: AppColors.progressTrack,
                borderRadius: BorderRadius.circular(
                  AppSpacing.progressBarHeight,
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                height: AppSpacing.progressBarHeight,
                width: width * progress,
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(
                    AppSpacing.progressBarHeight,
                  ),
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: width * progress - 3,
                ),
                child: Container(
                  height: 10,
                  width: 6,
                  decoration: BoxDecoration(
                    color: AppColors.mint,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
