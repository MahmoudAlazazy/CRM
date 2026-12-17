import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/today_work.dart';

/// "أرقامك الشهر ده" plus the agent's rank inside the team.
class TodayMonthCard extends StatelessWidget {
  const TodayMonthCard({required this.work, super.key});

  final TodayWork work;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            AppStrings.todayMonthNumbers,
            style: AppTypography.cardTitle.copyWith(fontSize: 13.5),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              _Number(
                value: ArabicDigits.of(work.monthLeads),
                label: AppStrings.todayMonthLeads,
              ),
              _Number(
                value: ArabicDigits.of(work.monthDeals),
                label: AppStrings.todayMonthDeals,
              ),
              _Number(
                value: AppStrings.replySpeed(work.replySeconds),
                label: AppStrings.todayMonthReply,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 9,
            ),
            decoration: const BoxDecoration(
              color: AppColors.infoRow,
              borderRadius: AppRadius.fieldBorder,
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.emoji_events_outlined,
                  size: 17,
                  color: AppColors.secondary,
                ),
                const SizedBox(width: 7),
                Text(
                  AppStrings.todayRank,
                  style: AppTypography.caption.copyWith(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                Text(
                  AppStrings.teamRank(work.teamRank, work.teamSize),
                  style: AppTypography.captionStrong.copyWith(
                    fontSize: 12,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: AppTypography.metricSmall.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: AppTypography.caption.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}
