import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/today_work.dart';

/// The four counters under the hero, built like the home counters.
class TodayStatsRow extends StatelessWidget {
  const TodayStatsRow({required this.stats, super.key});

  final TodayStats stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _StatCard(
            icon: Icons.assignment_turned_in_outlined,
            tint: AppColors.sandTint,
            foreground: AppColors.sandText,
            value: ArabicDigits.of(stats.total),
            label: AppStrings.todayTasks,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            icon: Icons.check_circle_outline_rounded,
            tint: AppColors.mintTint,
            foreground: AppColors.secondary,
            value: ArabicDigits.of(stats.done),
            label: AppStrings.todayDone,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            icon: Icons.error_outline_rounded,
            tint: AppColors.dangerTint,
            foreground: AppColors.danger,
            value: ArabicDigits.of(stats.late),
            label: AppStrings.todayLate,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            icon: Icons.place_outlined,
            tint: AppColors.neutralTint,
            foreground: AppColors.textSecondary,
            value: ArabicDigits.of(stats.viewings),
            label: AppStrings.todayViewings,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.tint,
    required this.foreground,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color tint;
  final Color foreground;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 26,
            width: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 15, color: foreground),
          ),
          const SizedBox(height: 1),
          Text(
            value,
            style: AppTypography.metric.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 0.5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }
}
