import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_top_bar.dart';

/// Guide screen: الردود الجاهزة والمهام — the `/` replies and every tag.
class SettingsRepliesScreen extends StatelessWidget {
  const SettingsRepliesScreen({super.key});

  static const List<(String, String, int)> _replies = <(String, String, int)>[
    (
      'ترحيب',
      'أهلًا بيك في سكنا. تحب أبعتلك الوحدات المتاحة ولا نحجز معاينة؟',
      412,
    ),
    ('الأسعار', 'الأسعار بتبدأ من 2,450,000 ج. تحب أبعتلك قائمة كاملة؟', 286),
    ('خطط السداد', 'المقدم بيبدأ من 10% والتقسيط لحد 8 سنين. تحب أحسبلك؟', 174),
    (
      'ميعاد المعاينة',
      'المعاينات من 11 الصبح لـ 6 بالليل. أنهي يوم يناسبك؟',
      139,
    ),
  ];

  static const List<String> _tags = <String>[
    'سأل عن السعر',
    'مستعجل',
    'ميزانية عالية',
    'بيتقسط',
    'اتكلم قبل كده',
    'متابعة',
    'مش جاهز',
    'معاينة اتحددت',
  ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.settingsReplies,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTopBar(
              title: AppStrings.settingsReplies,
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
                      AppStrings.settingsRepliesBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final (String, String, int) reply in _replies)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: AppCard(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      reply.$1,
                                      style: AppTypography.captionStrong
                                          .copyWith(fontSize: 12),
                                    ),
                                  ),
                                  Text(
                                    AppStrings.settingsReplyUsed(reply.$3),
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 10,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                reply.$2,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xs),
                    AppOutlinedButton(
                      label: AppStrings.settingsNewReply,
                      icon: Icons.add_rounded,
                      onPressed: () {},
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.settingsTags,
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: <Widget>[
                          for (final String tag in _tags)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.mintTint,
                                borderRadius: AppRadius.chipBorder,
                              ),
                              child: Text(
                                tag,
                                style: AppTypography.chip.copyWith(
                                  color: AppColors.accent,
                                ),
                              ),
                            ),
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
