import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/conversation.dart';

/// One conversation row in the inbox.
class ConversationTile extends StatelessWidget {
  const ConversationTile({required this.conversation, this.onTap, super.key});

  final Conversation conversation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.cardBorder,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.cardBorder,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    AppInitialAvatar(
                      initial: conversation.initial,
                      background: AppColors.mintChip,
                      foreground: AppColors.secondary,
                      size: 34,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  conversation.leadName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.cardTitle,
                                ),
                              ),
                              Text(
                                conversation.timeLabel,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 1),
                          Text(
                            conversation.lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    AppStatusChip(
                      label: conversation.stage,
                      background: AppColors.mintChip,
                      foreground: AppColors.secondary,
                    ),
                    const SizedBox(width: 6),
                    const AppStatusChip(
                      label: AppStrings.channelWhatsapp,
                      background: AppColors.neutralTint,
                      foreground: AppColors.textSecondary,
                    ),
                    const Spacer(),
                    if (conversation.isSnoozed)
                      const Icon(
                        Icons.snooze_rounded,
                        size: 16,
                        color: AppColors.sandText,
                      ),
                    if (conversation.isClosed)
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 16,
                        color: AppColors.textMuted,
                      ),
                    if (conversation.unreadCount > 0) ...<Widget>[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          ArabicDigits.of(conversation.unreadCount),
                          style: AppTypography.captionStrong.copyWith(
                            fontSize: 10,
                            color: AppColors.textOnPrimary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
