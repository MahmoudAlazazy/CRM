import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// One selectable card in an [AppChoiceGrid].
class AppChoice {
  const AppChoice({
    required this.value,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final String value;
  final IconData icon;
  final String title;
  final String? subtitle;
}

/// Two-column grid of selectable cards (industry, assignment rule).
class AppChoiceGrid extends StatelessWidget {
  const AppChoiceGrid({
    required this.choices,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<AppChoice> choices;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (int index = 0; index < choices.length; index += 2) {
      final AppChoice first = choices[index];
      final AppChoice? second = index + 1 < choices.length
          ? choices[index + 1]
          : null;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: _ChoiceCard(
                    choice: first,
                    isSelected: first.value == selected,
                    onTap: () => onSelected(first.value),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: second == null
                      ? const SizedBox.shrink()
                      : _ChoiceCard(
                          choice: second,
                          isSelected: second.value == selected,
                          onTap: () => onSelected(second.value),
                        ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.choice,
    required this.isSelected,
    required this.onTap,
  });

  final AppChoice choice;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.mint : AppColors.surface,
      borderRadius: AppRadius.cardBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardBorder,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            border: Border.all(
              color: isSelected ? AppColors.secondary : AppColors.border,
            ),
            boxShadow: isSelected ? AppShadows.none : AppShadows.card,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      choice.title,
                      textAlign: TextAlign.center,
                      style: AppTypography.cardTitle.copyWith(fontSize: 13.5),
                    ),
                    if (choice.subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          choice.subtitle!,
                          textAlign: TextAlign.center,
                          style: AppTypography.caption.copyWith(fontSize: 10),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Container(
                height: 34,
                width: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.surface : AppColors.mintTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(choice.icon, size: 18, color: AppColors.secondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
