import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/di/app_scope.dart';
import '../../../core/widgets/app_text_prompt.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page_header.dart';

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

  Future<void> _addReply(BuildContext context) async {
    final Future<void> Function(String, String)? createReply =
        AppScope.of(context).createReply;
    if (createReply == null) {
      return;
    }
    final Map<String, String>? values = await askForValues(
      context,
      title: AppStrings.settingsNewReply,
      labels: <String>['عنوان الرد', 'نص الرد'],
      hints: <String>['ترحيب', 'أهلاً بحضرتك…'],
    );
    if (values == null ||
        (values['عنوان الرد'] ?? '').isEmpty ||
        (values['نص الرد'] ?? '').isEmpty) {
      return;
    }
    try {
      await createReply(values['عنوان الرد']!, values['نص الرد']!);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اتحفظ الرد.')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نحفظ الرد دلوقتي.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.settingsReplies,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.settingsBarTitle,
            eyebrow: AppStrings.settingsEyebrow,
            headline: AppStrings.settingsReplies,
            description: AppStrings.settingsRepliesBody,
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
                      onPressed: () => _addReply(context),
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
