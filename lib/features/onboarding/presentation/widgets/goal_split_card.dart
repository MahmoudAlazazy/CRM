import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_choice_card.dart';
import '../../domain/onboarding_enums.dart';

/// How the deals goal is split between the advisors.
class GoalSplitCard extends StatelessWidget {
  const GoalSplitCard({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final GoalSplit selected;
  final ValueChanged<GoalSplit> onSelected;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            AppStrings.goalsAdvisorsTitle,
            style: AppTypography.cardTitle.copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppChoiceGrid(
            choices: const <AppChoice>[
              AppChoice(
                value: 'perAdvisor',
                icon: Icons.person_outline_rounded,
                title: AppStrings.goalsPerAdvisor,
              ),
              AppChoice(
                value: 'equalSplit',
                icon: Icons.balance_rounded,
                title: AppStrings.goalsEqualSplit,
              ),
            ],
            selected: selected.name,
            onSelected: (String value) => onSelected(
              GoalSplit.values.firstWhere(
                (GoalSplit item) => item.name == value,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppStrings.goalsAdvisorsNote,
            style: AppTypography.caption.copyWith(
              fontSize: 10.5,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
