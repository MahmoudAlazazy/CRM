import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/today_task.dart';

/// One task row, built like a customer row: tinted icon, bold title, one gray
/// line, a small completion box and the arrow at the end.
class TodayTaskCard extends StatelessWidget {
  const TodayTaskCard({
    required this.task,
    required this.onToggle,
    required this.onOpen,
    super.key,
  });

  final TodayTask task;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final bool isLate = task.isLate && !task.isDone;
    final _KindStyle style = _KindStyle.of(task.kind);

    return AppCard(
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.cardBorder,
        child: InkWell(
          onTap: onOpen,
          borderRadius: AppRadius.cardBorder,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.cardPadding,
              vertical: 11,
            ),
            child: Row(
              children: <Widget>[
                Container(
                  height: 36,
                  width: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: style.tint,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(style.icon, size: 18, color: style.foreground),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyStrong.copyWith(
                          color: task.isDone
                              ? AppColors.textMuted
                              : AppColors.textPrimary,
                          decoration: task.isDone
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: <Widget>[
                          Text(
                            '${style.label} · ',
                            style: AppTypography.caption.copyWith(
                              fontSize: 10.5,
                            ),
                          ),
                          Text(
                            task.time,
                            style: AppTypography.caption.copyWith(
                              fontSize: 10.5,
                              color: isLate
                                  ? AppColors.danger
                                  : AppColors.textSecondary,
                            ),
                          ),
                          if (isLate) ...<Widget>[
                            const SizedBox(width: 3),
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 12,
                              color: AppColors.danger,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        task.meta,
                        maxLines: 2,
                        style: AppTypography.caption.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                _CheckBox(checked: task.isDone, onTap: onToggle),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_left_rounded,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckBox extends StatelessWidget {
  const _CheckBox({required this.checked, required this.onTap});

  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 20,
        width: 20,
        decoration: BoxDecoration(
          color: checked ? AppColors.secondary : AppColors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: checked ? AppColors.secondary : AppColors.border,
            width: 1.5,
          ),
        ),
        child: checked
            ? const Icon(
                Icons.check_rounded,
                size: 13,
                color: AppColors.textOnPrimary,
              )
            : null,
      ),
    );
  }
}

class _KindStyle {
  const _KindStyle({
    required this.label,
    required this.icon,
    required this.tint,
    required this.foreground,
  });

  final String label;
  final IconData icon;
  final Color tint;
  final Color foreground;

  static _KindStyle of(TodayTaskKind kind) {
    switch (kind) {
      case TodayTaskKind.reply:
        return const _KindStyle(
          label: AppStrings.todayTaskReply,
          icon: Icons.chat_bubble_outline_rounded,
          tint: AppColors.mintTint,
          foreground: AppColors.secondary,
        );
      case TodayTaskKind.followUp:
        return const _KindStyle(
          label: AppStrings.todayTaskFollowUp,
          icon: Icons.autorenew_rounded,
          tint: AppColors.sandTint,
          foreground: AppColors.sandText,
        );
      case TodayTaskKind.viewing:
        return const _KindStyle(
          label: AppStrings.todayTaskViewing,
          icon: Icons.event_outlined,
          tint: AppColors.neutralTint,
          foreground: AppColors.textSecondary,
        );
      case TodayTaskKind.system:
        return const _KindStyle(
          label: AppStrings.todayTaskSystem,
          icon: Icons.smart_toy_outlined,
          tint: AppColors.mintTint,
          foreground: AppColors.secondary,
        );
    }
  }
}
