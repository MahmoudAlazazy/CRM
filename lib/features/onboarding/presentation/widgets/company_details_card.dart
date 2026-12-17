import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_picker_field.dart';
import '../../../../core/widgets/app_text_field.dart';

/// Company name, city, timezone and sales-team size.
class CompanyDetailsCard extends StatelessWidget {
  const CompanyDetailsCard({
    required this.nameController,
    required this.cityController,
    required this.timezone,
    required this.teamSize,
    required this.onPickTimezone,
    required this.onPickTeamSize,
    required this.onAddBranch,
    super.key,
  });

  final TextEditingController nameController;
  final TextEditingController cityController;
  final String timezone;
  final String teamSize;
  final VoidCallback onPickTimezone;
  final VoidCallback onPickTeamSize;
  final VoidCallback onAddBranch;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            label: AppStrings.companyNameLabel,
            hint: AppStrings.companyNameHint,
            controller: nameController,
            height: 44,
            labelGap: 8,
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: AppPickerField(
                  label: AppStrings.companyTimezoneLabel,
                  value: timezone,
                  hint: AppStrings.pickerChoose,
                  onTap: onPickTimezone,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(
                  label: AppStrings.companyCityLabel,
                  hint: AppStrings.companyCityHint,
                  controller: cityController,
                  height: 44,
                  labelGap: 8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            AppStrings.companyTeamSizeLabel,
            style: AppTypography.label,
          ),
          const SizedBox(height: 13),
          Row(
            children: <Widget>[
              Expanded(
                child: AppPickerField(
                  value: teamSize,
                  hint: AppStrings.pickerChoose,
                  onTap: onPickTeamSize,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: _AddBranchButton(onPressed: onAddBranch)),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddBranchButton extends StatelessWidget {
  const _AddBranchButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.fieldBorder,
      child: InkWell(
        onTap: onPressed,
        borderRadius: AppRadius.fieldBorder,
        child: Container(
          height: AppSpacing.fieldHeight - 4,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: AppRadius.fieldBorder,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.add_rounded,
                size: 16,
                color: AppColors.secondary,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  AppStrings.companyAddBranch,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyStrong.copyWith(
                    fontSize: 12,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
