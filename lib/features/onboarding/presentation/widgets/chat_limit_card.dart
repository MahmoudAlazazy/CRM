import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';

/// Cap on how many open conversations one advisor can hold.
class ChatLimitCard extends StatelessWidget {
  const ChatLimitCard({required this.controller, super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            AppStrings.assignmentChatsTitle,
            style: AppTypography.cardTitle,
          ),
          const SizedBox(height: 10),
          AppTextField(
            label: AppStrings.assignmentChatsLabel,
            hint: AppStrings.assignmentChatsHint,
            controller: controller,
            height: 44,
            labelGap: 8,
            keyboardType: TextInputType.number,
          ),
        ],
      ),
    );
  }
}
