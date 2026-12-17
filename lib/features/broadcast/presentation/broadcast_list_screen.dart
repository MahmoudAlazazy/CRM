import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../data/mock_broadcast_data.dart';
import '../domain/campaign.dart';
import 'broadcast_composer_screen.dart';

/// Guide screen: قائمة الرسائل الجماعية — every campaign and what it did.
class BroadcastListScreen extends StatelessWidget {
  const BroadcastListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.broadcast,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTopBar(
              title: AppStrings.broadcastTitle,
              leadingIcon: Icons.chevron_left_rounded,
              onLeading: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      AppStrings.broadcastBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppPrimaryButton(
                      label: AppStrings.broadcastNew,
                      icon: Icons.campaign_outlined,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const BroadcastComposerScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (final Campaign campaign in MockBroadcastData.campaigns)
                      _CampaignCard(campaign: campaign),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CampaignCard extends StatelessWidget {
  const _CampaignCard({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final (
      String label,
      Color background,
      Color foreground,
    ) = switch (campaign.status) {
      CampaignStatus.scheduled => (
        AppStrings.broadcastScheduled,
        AppColors.sandChip,
        AppColors.sandText,
      ),
      CampaignStatus.sending => (
        AppStrings.broadcastSending,
        AppColors.blueTint,
        AppColors.blueText,
      ),
      CampaignStatus.done => (
        AppStrings.broadcastDone,
        AppColors.mintChip,
        AppColors.accent,
      ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        campaign.name,
                        style: AppTypography.cardTitle.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${campaign.scheduledAt} · ${campaign.sender}',
                        style: AppTypography.caption.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                AppStatusChip(
                  label: label,
                  background: background,
                  foreground: foreground,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: <Widget>[
                _Stat(
                  label: AppStrings.broadcastAudience,
                  value: campaign.audience,
                ),
                _Stat(label: AppStrings.broadcastSent, value: campaign.sent),
                _Stat(
                  label: AppStrings.broadcastDelivered,
                  value: campaign.delivered,
                ),
                _Stat(label: AppStrings.broadcastRead, value: campaign.read),
                _Stat(
                  label: AppStrings.broadcastReplies,
                  value: campaign.replies,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '$value',
            style: AppTypography.captionStrong.copyWith(fontSize: 12),
          ),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 9,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
