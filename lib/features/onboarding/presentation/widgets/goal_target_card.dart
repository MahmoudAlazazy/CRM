import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';

/// Company goal for the month: amount, deals and viewings.
class GoalTargetCard extends StatelessWidget {
  const GoalTargetCard({
    required this.amount,
    required this.deals,
    required this.viewings,
    super.key,
  });

  final TextEditingController amount;
  final TextEditingController deals;
  final TextEditingController viewings;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            AppStrings.goalsCompanyTarget,
            style: AppTypography.cardTitle.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 2),
          Text(
            AppStrings.goalsCompanyTargetHint,
            style: AppTypography.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: AppStrings.goalsCompanyTargetHint,
            controller: amount,
            hint: AppStrings.goalsAmountHint,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: AppTextField(
                  label: AppStrings.goalsDeals,
                  controller: deals,
                  hint: AppStrings.goalsCountHint,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  label: AppStrings.goalsViewings,
                  controller: viewings,
                  hint: AppStrings.goalsCountHint,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
