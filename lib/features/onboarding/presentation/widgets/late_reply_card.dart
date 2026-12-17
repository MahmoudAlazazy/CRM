import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_picker_field.dart';
import '../../../../core/widgets/app_text_field.dart';

/// What happens when nobody answers a new customer in time.
class LateReplyCard extends StatelessWidget {
  const LateReplyCard({
    required this.minutesController,
    required this.target,
    required this.onPickTarget,
    super.key,
  });

  final TextEditingController minutesController;
  final String target;
  final VoidCallback onPickTarget;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            AppStrings.assignmentLateTitle,
            style: AppTypography.cardTitle,
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: AppPickerField(
                  label: AppStrings.assignmentLateTargetLabel,
                  value: target,
                  hint: AppStrings.pickerChoose,
                  onTap: onPickTarget,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(
                  label: AppStrings.assignmentLateMinutesLabel,
                  hint: AppStrings.assignmentLateMinutesHint,
                  controller: minutesController,
                  height: 44,
                  labelGap: 8,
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
