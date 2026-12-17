import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/conversation.dart';

/// One entry of the thread: message, internal note, event or AI summary.
class ChatEntryBubble extends StatelessWidget {
  const ChatEntryBubble({required this.entry, super.key});

  final ChatEntry entry;

  @override
  Widget build(BuildContext context) {
    if (entry.kind == ChatEntryKind.event) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          entry.text,
          textAlign: TextAlign.center,
          style: AppTypography.caption.copyWith(
            fontSize: 10.5,
            color: AppColors.textMuted,
          ),
        ),
      );
    }

    final bool isOutgoing = entry.kind == ChatEntryKind.outgoing;
    final bool isNote = entry.kind == ChatEntryKind.internalNote;
    final bool isAi = entry.kind == ChatEntryKind.aiSummary;

    final Color background = isNote
        ? AppColors.sandChip
        : isAi
        ? AppColors.mint
        : isOutgoing
        ? AppColors.mintChip
        : AppColors.surface;

    return Align(
      alignment: isOutgoing
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isNote || isAi ? Colors.transparent : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (isNote || isAi)
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  isNote ? 'ملاحظة داخلية' : 'ملخص الذكاء الاصطناعي',
                  style: AppTypography.captionStrong.copyWith(
                    fontSize: 10,
                    color: isNote ? AppColors.sandText : AppColors.secondary,
                  ),
                ),
              ),
            Text(
              entry.text,
              style: AppTypography.body.copyWith(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              entry.timeLabel,
              style: AppTypography.caption.copyWith(fontSize: 9.5),
            ),
          ],
        ),
      ),
    );
  }
}
