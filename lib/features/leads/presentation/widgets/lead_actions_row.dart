import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/whatsapp_icon.dart';

/// Call / WhatsApp / task actions on the lead profile.
class LeadActionsRow extends StatelessWidget {
  const LeadActionsRow({
    required this.onCall,
    this.onWhatsapp,
    this.onTask,
    super.key,
  });

  final VoidCallback onCall;
  final VoidCallback? onWhatsapp;
  final VoidCallback? onTask;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: AppActionButton(
            label: AppStrings.actionCall,
            icon: Icons.phone_in_talk_outlined,
            isPrimary: true,
            onPressed: onCall,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: AppActionButton(
            label: AppStrings.actionWhatsapp,
            icon: Icons.chat_bubble_outline_rounded,
            onPressed: onWhatsapp,
            iconWidget: const WhatsAppIcon(size: 17),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: AppActionButton(
            label: AppStrings.actionTask,
            icon: Icons.assignment_turned_in_outlined,
            onPressed: onTask,
          ),
        ),
      ],
    );
  }
}
