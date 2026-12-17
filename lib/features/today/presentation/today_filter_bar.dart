import 'package:material_ui/material_ui.dart';

import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../domain/today_task.dart';

/// The five filters the guide lists above the task list.
enum TodayTaskFilter { all, late, reply, followUp, viewing }

extension TodayTaskFilterMatch on TodayTaskFilter {
  String get label {
    switch (this) {
      case TodayTaskFilter.all:
        return AppStrings.todayFilterAll;
      case TodayTaskFilter.late:
        return AppStrings.todayFilterLate;
      case TodayTaskFilter.reply:
        return AppStrings.todayFilterReplies;
      case TodayTaskFilter.followUp:
        return AppStrings.todayFilterFollowUps;
      case TodayTaskFilter.viewing:
        return AppStrings.todayFilterViewings;
    }
  }

  bool matches(TodayTask task) {
    switch (this) {
      case TodayTaskFilter.all:
        return true;
      case TodayTaskFilter.late:
        return task.isLate && !task.isDone;
      case TodayTaskFilter.reply:
        return task.kind == TodayTaskKind.reply;
      case TodayTaskFilter.followUp:
        return task.kind == TodayTaskKind.followUp;
      case TodayTaskFilter.viewing:
        return task.kind == TodayTaskKind.viewing;
    }
  }
}

/// Horizontal pill row for the task filters.
class TodayFilterBar extends StatelessWidget {
  const TodayFilterBar({
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final TodayTaskFilter selected;
  final ValueChanged<TodayTaskFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final TodayTaskFilter filter
              in TodayTaskFilter.values) ...<Widget>[
            _FilterPill(
              label: filter.label,
              isActive: filter == selected,
              onTap: () => onSelect(filter),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? AppColors.navPill : AppColors.surface,
      borderRadius: AppRadius.chipBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.chipBorder,
        child: Container(
          height: 34,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            borderRadius: AppRadius.chipBorder,
            border: Border.all(
              color: isActive ? AppColors.navPill : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.captionStrong.copyWith(
              fontSize: 12,
              color: isActive ? AppColors.accent : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
