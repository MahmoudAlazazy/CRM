import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';

/// Working hours, used later by the assignment rules and the auto reply.
class CompanyScheduleCard extends StatelessWidget {
  const CompanyScheduleCard({
    required this.fromController,
    required this.toController,
    super.key,
  });

  final TextEditingController fromController;
  final TextEditingController toController;

  @override
  Widget build(BuildContext context) {
    const Widget clock = Icon(
      Icons.schedule_rounded,
      size: 18,
      color: AppColors.textSecondary,
    );

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            AppStrings.companyScheduleTitle,
            style: AppTypography.cardTitle,
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: AppTextField(
                  label: AppStrings.companyScheduleFrom,
                  hint: '--:--',
                  controller: fromController,
                  height: 44,
                  labelGap: 8,
                  keyboardType: TextInputType.datetime,
                  trailing: clock,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(
                  label: AppStrings.companyScheduleTo,
                  hint: '--:--',
                  controller: toController,
                  height: 44,
                  labelGap: 8,
                  keyboardType: TextInputType.datetime,
                  trailing: clock,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppStrings.companyScheduleNote,
            style: AppTypography.caption.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}
