import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Mint panel that repeats the goal as the user types.
class GoalSummaryPanel extends StatelessWidget {
  const GoalSummaryPanel({
    required this.amount,
    required this.counts,
    super.key,
  });

  final String amount;
  final String counts;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: const BoxDecoration(
        color: AppColors.mint,
        borderRadius: AppRadius.cardBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                AppStrings.goalsSummaryTitle,
                style: AppTypography.bodyStrong.copyWith(fontSize: 12.5),
              ),
              const Spacer(),
              Text(
                AppStrings.goalsSummaryLive,
                style: AppTypography.caption.copyWith(
                  fontSize: 10,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          _Row(label: AppStrings.goalsSummarySales, value: amount),
          const SizedBox(height: 5),
          _Row(label: AppStrings.goalsSummaryCounts, value: counts),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
        ),
      ],
    );
  }
}
