import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/conversation.dart';

/// Inbox tabs: الكل / بتوعي / بساعد فيها / مش متعينة / متأجلة / مقفولة.
class ConversationFilters extends StatelessWidget {
  const ConversationFilters({
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final ConversationFilter selected;
  final ValueChanged<ConversationFilter> onSelect;

  static const Map<ConversationFilter, String> _labels =
      <ConversationFilter, String>{
        ConversationFilter.all: AppStrings.filterAll,
        ConversationFilter.mine: AppStrings.filterMine,
        ConversationFilter.helping: AppStrings.filterHelping,
        ConversationFilter.unassigned: AppStrings.filterUnassigned,
        ConversationFilter.snoozed: AppStrings.filterSnoozed,
        ConversationFilter.closed: AppStrings.filterClosed,
      };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: <Widget>[
          for (final MapEntry<ConversationFilter, String> entry
              in _labels.entries)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: _FilterPill(
                label: entry.value,
                isActive: entry.key == selected,
                onTap: () => onSelect(entry.key),
              ),
            ),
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
      color: isActive ? AppColors.secondary : AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive ? AppColors.secondary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.chip.copyWith(
              fontSize: 11.5,
              color: isActive
                  ? AppColors.textOnPrimary
                  : AppColors.textSecondary,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
