import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_picker_field.dart';
import '../../../../core/widgets/app_text_field.dart';

/// One team member: email, role and team name, plus the add action.
class TeamMemberForm extends StatelessWidget {
  const TeamMemberForm({
    required this.emailController,
    required this.teamController,
    required this.roleLabel,
    required this.onPickRole,
    required this.onAdd,
    required this.showEmptyNote,
    super.key,
  });

  final TextEditingController emailController;
  final TextEditingController teamController;
  final String roleLabel;
  final VoidCallback onPickRole;
  final VoidCallback onAdd;
  final bool showEmptyNote;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  AppStrings.teamNewMemberTitle,
                  style: AppTypography.cardTitle,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.mintChip,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  AppStrings.teamNewMemberBadge,
                  style: AppTypography.chip.copyWith(
                    fontSize: 10,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppTextField(
            label: AppStrings.teamEmailLabel,
            hint: AppStrings.teamEmailHint,
            controller: emailController,
            height: 44,
            labelGap: 8,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: AppPickerField(
                  label: AppStrings.teamRoleLabel,
                  value: roleLabel,
                  hint: AppStrings.pickerChoose,
                  height: 44,
                  labelGap: 8,
                  onTap: onPickRole,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(
                  label: AppStrings.teamTeamLabel,
                  hint: AppStrings.teamTeamHint,
                  controller: teamController,
                  height: 44,
                  labelGap: 8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Material(
            color: AppColors.surface,
            borderRadius: AppRadius.fieldBorder,
            child: InkWell(
              onTap: onAdd,
              borderRadius: AppRadius.fieldBorder,
              child: Container(
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.fieldBorder,
                  border: Border.all(color: AppColors.secondary),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      AppStrings.teamAddMember,
                      style: AppTypography.button.copyWith(
                        fontSize: 12.5,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (showEmptyNote)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                AppStrings.teamEmptyMembers,
                textAlign: TextAlign.start,
                style: AppTypography.caption.copyWith(fontSize: 10.5),
              ),
            ),
        ],
      ),
    );
  }
}
