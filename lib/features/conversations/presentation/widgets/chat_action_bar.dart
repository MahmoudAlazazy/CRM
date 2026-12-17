import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Stage + assign + assistant + snooze + close, above the thread.
class ChatActionBar extends StatelessWidget {
  const ChatActionBar({
    required this.stageLabel,
    required this.onStage,
    required this.onAssign,
    required this.onAssistant,
    required this.onSnooze,
    required this.onClose,
    super.key,
  });

  final String stageLabel;
  final VoidCallback onStage;
  final VoidCallback onAssign;
  final VoidCallback onAssistant;
  final VoidCallback onSnooze;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        children: <Widget>[
          _BarChip(
            label: '${AppStrings.stageAction}: $stageLabel',
            icon: Icons.flag_outlined,
            onTap: onStage,
            isPrimary: true,
          ),
          _BarChip(
            label: AppStrings.assignAction,
            icon: Icons.person_add_alt_1_outlined,
            onTap: onAssign,
          ),
          _BarChip(
            label: '+ ${AppStrings.assistantAction}',
            icon: Icons.group_add_outlined,
            onTap: onAssistant,
          ),
          _BarChip(
            label: AppStrings.snoozeAction,
            icon: Icons.snooze_rounded,
            onTap: onSnooze,
          ),
          _BarChip(
            label: AppStrings.closeAction,
            icon: Icons.lock_outline_rounded,
            onTap: onClose,
          ),
        ],
      ),
    );
  }
}

class _BarChip extends StatelessWidget {
  const _BarChip({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final Color background = isPrimary
        ? AppColors.secondary
        : AppColors.surface;
    final Color foreground = isPrimary
        ? AppColors.textOnPrimary
        : AppColors.secondary;

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 6),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isPrimary ? AppColors.secondary : AppColors.border,
              ),
            ),
            child: Row(
              children: <Widget>[
                Icon(icon, size: 15, color: foreground),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: AppTypography.chip.copyWith(
                    fontSize: 11.5,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
