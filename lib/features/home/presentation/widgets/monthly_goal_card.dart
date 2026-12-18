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
                child: Icon(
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

  /// The knob is 6 wide, so its centre sits 3 from its start edge.
  static const double _knobWidth = 6;

  @override
  Widget build(BuildContext context) {
    // The server sends 0 for a company that has not closed a deal yet, and can
    // send more than 100 when the month beats its target. Neither may reach a
    // width or a padding calculation raw: a zero goal once produced a negative
    // padding and took the whole home screen down.
    final double ratio = progress.isFinite ? progress.clamp(0.0, 1.0) : 0.0;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width =
            constraints.hasBoundedWidth && constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 0;
        final double filled = width * ratio;
        final double knobStart =
            (filled - _knobWidth / 2).clamp(0.0, (width - _knobWidth).clamp(0.0, width));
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
                width: filled,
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
                padding: EdgeInsetsDirectional.only(start: knobStart),
                child: Container(
                  height: 10,
                  width: _knobWidth,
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
