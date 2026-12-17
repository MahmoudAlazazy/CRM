import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_settings_row.dart';
import '../../../core/widgets/app_top_bar.dart';

/// Guide screen: الإعدادات — company details and the eleven settings sections.
class SettingsCompanyScreen extends StatelessWidget {
  const SettingsCompanyScreen({super.key});

  static const List<(IconData, String, String)>
  _sections = <(IconData, String, String)>[
    (Icons.business_outlined, AppStrings.settingsCompany, 'البيانات الأساسية'),
    (Icons.groups_outlined, AppStrings.settingsStaff, 'المستخدمين والفرق'),
    (
      Icons.admin_panel_settings_outlined,
      AppStrings.settingsRoles,
      'مين يقدر يعمل إيه',
    ),
    (Icons.link_rounded, AppStrings.settingsChannels, 'أرقام واتساب والقنوات'),
    (Icons.alt_route_rounded, AppStrings.settingsRouting, 'توزيع الليدز'),
    (Icons.view_kanban_outlined, AppStrings.settingsStages, 'مراحل العميل'),
    (Icons.tune_rounded, AppStrings.settingsFields, 'حقول زيادة للعميل'),
    (Icons.quickreply_outlined, AppStrings.settingsReplies, 'ردود وتاسكات'),
    (
      Icons.notifications_none_rounded,
      AppStrings.settingsNotifications,
      'تنبيهات الفريق',
    ),
    (Icons.history_rounded, AppStrings.settingsAudit, 'مين عمل إيه'),
    (
      Icons.workspace_premium_outlined,
      AppStrings.settingsBilling,
      'الباقة والفواتير',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.settingsCompany,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTopBar(
              title: AppStrings.settingsTitle,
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
                      AppStrings.settingsBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _Field(
                            label: AppStrings.settingsName,
                            value: 'سكنا للتطوير العقاري',
                          ),
                          const SizedBox(height: 8),
                          _Field(
                            label: AppStrings.settingsFieldLabel,
                            value: 'عقارات',
                          ),
                          const SizedBox(height: 8),
                          _Field(
                            label: AppStrings.settingsTimezone,
                            value: 'القاهرة',
                          ),
                          const SizedBox(height: 8),
                          _Field(
                            label: AppStrings.settingsLanguage,
                            value: 'العربية',
                          ),
                          const SizedBox(height: 8),
                          _Field(
                            label: AppStrings.settingsWorkHours,
                            value: '10 الصبح — 6 بالليل',
                          ),
                          const SizedBox(height: 8),
                          _Field(
                            label: AppStrings.settingsHolidays,
                            value: 'الجمعة',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.settingsSections,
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
                          for (
                            int i = 0;
                            i < _sections.length;
                            i++
                          ) ...<Widget>[
                            AppSettingsRow(
                              icon: _sections[i].$1,
                              title: _sections[i].$2,
                              subtitle: _sections[i].$3,
                              trailing: Icon(
                                Icons.chevron_left_rounded,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                              onTap: () {},
                            ),
                            if (i != _sections.length - 1)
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

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
        ),
      ],
    );
  }
}
