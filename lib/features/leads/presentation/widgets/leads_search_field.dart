import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// White search field at the top of the leads list.
class LeadsSearchField extends StatelessWidget {
  const LeadsSearchField({this.onChanged, super.key});

  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 47,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.secondary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              style: AppTypography.field,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: AppStrings.leadsSearchHint,
                hintStyle: AppTypography.fieldHint.copyWith(fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
