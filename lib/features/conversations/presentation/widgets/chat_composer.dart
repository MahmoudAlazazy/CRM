import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Reply / internal note composer with the AI and canned-reply actions.
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    required this.controller,
    required this.isNote,
    required this.onModeChanged,
    required this.onSend,
    required this.onSuggestReply,
    required this.onSummarize,
    required this.onCannedReplies,
    required this.onAttach,
    super.key,
  });

  final TextEditingController controller;
  final bool isNote;
  final ValueChanged<bool> onModeChanged;
  final VoidCallback onSend;
  final VoidCallback onSuggestReply;
  final VoidCallback onSummarize;
  final VoidCallback onCannedReplies;
  final VoidCallback onAttach;

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.page,
        8,
        AppSpacing.page,
        bottomInset > 0 ? bottomInset : AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              _ModeChip(
                label: AppStrings.replyTab,
                isActive: !isNote,
                onTap: () => onModeChanged(false),
              ),
              const SizedBox(width: 6),
              _ModeChip(
                label: AppStrings.internalNoteTab,
                isActive: isNote,
                onTap: () => onModeChanged(true),
              ),
              const Spacer(),
              _MiniAction(
                label: AppStrings.cannedReplies,
                icon: Icons.bolt_outlined,
                onTap: onCannedReplies,
              ),
              const SizedBox(width: 8),
              _MiniAction(
                label: AppStrings.summarizeThread,
                icon: Icons.auto_awesome_outlined,
                onTap: onSummarize,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
            decoration: BoxDecoration(
              color: isNote ? AppColors.sandChip : AppColors.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isNote ? AppColors.sandTint : AppColors.border,
              ),
            ),
            child: Row(
              children: <Widget>[
                IconButton(
                  onPressed: onAttach,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.attach_file_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    style: AppTypography.field.copyWith(fontSize: 13),
                    maxLines: 3,
                    minLines: 1,
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: isNote
                          ? AppStrings.internalNoteHint
                          : AppStrings.replyHint,
                      hintStyle: AppTypography.fieldHint.copyWith(
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onSuggestReply,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.auto_fix_high_rounded,
                    size: 18,
                    color: AppColors.secondary,
                  ),
                ),
                Material(
                  color: AppColors.secondary,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: onSend,
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      height: 34,
                      width: 34,
                      child: Icon(
                        Icons.send_rounded,
                        size: 17,
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? AppColors.mintChip : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? AppColors.mintChip : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.chip.copyWith(
            fontSize: 11,
            color: isActive ? AppColors.secondary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Icon(icon, size: 14, color: AppColors.secondary),
          const SizedBox(width: 3),
          Text(
            label,
            style: AppTypography.chip.copyWith(
              fontSize: 10.5,
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
