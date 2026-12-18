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
import '../../../core/widgets/app_page_header.dart';

/// Guide screen: القنوات — every connected WhatsApp number and its state.
class SettingsChannelsScreen extends StatelessWidget {
  const SettingsChannelsScreen({super.key});

  static const List<(String, String, bool)> _numbers = <(String, String, bool)>[
    ('0100 123 4567', 'سيلز المبيعات', true),
    ('0100 987 6543', 'فريق المعاينات', true),
    ('0111 555 0199', 'خدمة العملاء', false),
    ('0122 400 7788', 'فريق أ', true),
  ];

  static const List<(IconData, String)> _coming = <(IconData, String)>[
    (Icons.facebook_rounded, AppStrings.settingsChannelFacebook),
    (Icons.camera_alt_outlined, AppStrings.settingsChannelInstagram),
    (Icons.language_rounded, AppStrings.settingsChannelWebForm),
    (Icons.verified_outlined, AppStrings.settingsChannelOfficial),
  ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.settingsChannels,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.settingsBarTitle,
            eyebrow: AppStrings.settingsEyebrow,
            headline: AppStrings.settingsChannels,
            description: AppStrings.settingsChannelsBody,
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
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 2,
                      ),
                      child: Column(
                        children: <Widget>[
                          for (int i = 0; i < _numbers.length; i++) ...<Widget>[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                children: <Widget>[
                                  Container(
                                    height: 34,
                                    width: 34,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: _numbers[i].$3
                                          ? AppColors.mintTint
                                          : AppColors.dangerTint,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.chat_bubble_outline_rounded,
                                      size: 17,
                                      color: _numbers[i].$3
                                          ? AppColors.accent
                                          : AppColors.danger,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: Text(
                                            _numbers[i].$1,
                                            style: AppTypography.captionStrong
                                                .copyWith(fontSize: 12),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _numbers[i].$2,
                                          style: AppTypography.caption.copyWith(
                                            fontSize: 10,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  AppStatusChip(
                                    label: _numbers[i].$3
                                        ? AppStrings.settingsChannelConnected
                                        : AppStrings.settingsChannelBroken,
                                    background: _numbers[i].$3
                                        ? AppColors.mintChip
                                        : AppColors.dangerTint,
                                    foreground: _numbers[i].$3
                                        ? AppColors.accent
                                        : AppColors.danger,
                                  ),
                                ],
                              ),
                            ),
                            if (i != _numbers.length - 1)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.divider,
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppPrimaryButton(
                      label: AppStrings.settingsChannelRescan,
                      icon: Icons.qr_code_scanner_rounded,
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (BuildContext dialogContext) => AlertDialog(
                          title: const Text('ربط واتساب مش متاح دلوقتي'),
                          content: const Text(
                            'ربط الرقم محتاج خدمة واتساب شغالة على السيرفر ٢٤ ساعة، '
                            'ولسه متعملتش. لما تتركب، الزرار ده هيولّد QR حقيقي.',
                          ),
                          actions: <Widget>[
                            TextButton(
                              onPressed: () => Navigator.of(dialogContext).pop(),
                              child: const Text('تمام'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.settingsChannelMore,
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 2,
                      ),
                      child: Column(
                        children: <Widget>[
                          for (int i = 0; i < _coming.length; i++) ...<Widget>[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    _coming[i].$1,
                                    size: 18,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      _coming[i].$2,
                                      style: AppTypography.caption.copyWith(
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                  AppStatusChip(
                                    label: AppStrings.settingsChannelSoon,
                                    background: AppColors.neutralTint,
                                    foreground: AppColors.textMuted,
                                  ),
                                ],
                              ),
                            ),
                            if (i != _coming.length - 1)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.divider,
                              ),
                          ],
                        ],
                      ),
                    ),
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
