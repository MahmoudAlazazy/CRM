import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_top_bar.dart';

/// Guide screen: سجل المراجعة — who changed what in the settings, and when.
class SettingsAuditScreen extends StatelessWidget {
  const SettingsAuditScreen({super.key});

  static const List<(String, String, String, String)> _entries =
      <(String, String, String, String)>[
        (
          'سارة علي',
          'غيّرت قاعدة توزيع الواتساب',
          'من التناوب لفريق أ إلى التوزيع بالأوزان',
          'النهارده 2:40 م',
        ),
        (
          'محمود محمد',
          'دعا موظف جديد',
          'كريم فؤاد — سيلز في فريق ب',
          'النهارده 11:15 ص',
        ),
        ('أحمد حسن', 'صدّر قائمة العملاء', '412 عميل', 'امبارح 5:20 م'),
        (
          'محمود محمد',
          'غيّر صلاحية',
          'مدير الفريق بقى يقدر يبعت رسائل جماعية',
          'امبارح 10:05 ص',
        ),
        (
          'سارة علي',
          'عدّلت مرحلة',
          'اسم "معاينة" اتغير لـ"زيارة وحدة"',
          '12 نوفمبر 4:30 م',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.settingsAudit,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTopBar(
              title: AppStrings.settingsAudit,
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
                      AppStrings.settingsAuditBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final (String, String, String, String) entry
                        in _entries)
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
                                      entry.$1,
                                      style: AppTypography.captionStrong
                                          .copyWith(fontSize: 12),
                                    ),
                                  ),
                                  Text(
                                    entry.$4,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 9.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                entry.$2,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                              if (entry.$3.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 2),
                                Text(
                                  entry.$3,
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 10,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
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
