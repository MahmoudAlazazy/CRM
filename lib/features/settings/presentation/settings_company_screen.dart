import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_settings_row.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../auth/domain/app_permission.dart';
import '../../auth/presentation/session_controller.dart';

/// Guide screen: الإعدادات — company details and the eleven settings sections.
class SettingsCompanyScreen extends StatelessWidget {
  const SettingsCompanyScreen({super.key});

  static const List<(IconData, AppScreen, String, String)>
  _sections = <(IconData, AppScreen, String, String)>[
    (
      Icons.business_outlined,
      AppScreen.settingsCompany,
      AppStrings.settingsCompany,
      'البيانات الأساسية',
    ),
    (
      Icons.groups_outlined,
      AppScreen.settingsStaff,
      AppStrings.settingsStaff,
      'المستخدمين والفرق',
    ),
    (
      Icons.admin_panel_settings_outlined,
      AppScreen.settingsRoles,
      AppStrings.settingsRoles,
      'مين يقدر يعمل إيه',
    ),
    (
      Icons.link_rounded,
      AppScreen.settingsChannels,
      AppStrings.settingsChannels,
      'أرقام واتساب والقنوات',
    ),
    (
      Icons.alt_route_rounded,
      AppScreen.settingsRouting,
      AppStrings.settingsRouting,
      'توزيع الليدز',
    ),
    (
      Icons.view_kanban_outlined,
      AppScreen.settingsStages,
      AppStrings.settingsStages,
      'مراحل العميل',
    ),
    (
      Icons.tune_rounded,
      AppScreen.settingsFields,
      AppStrings.settingsFields,
      'حقول زيادة للعميل',
    ),
    (
      Icons.quickreply_outlined,
      AppScreen.settingsReplies,
      AppStrings.settingsReplies,
      'ردود وتاسكات',
    ),
    (
      Icons.notifications_none_rounded,
      AppScreen.settingsNotifications,
      AppStrings.settingsNotifications,
      'تنبيهات الفريق',
    ),
    (
      Icons.history_rounded,
      AppScreen.settingsAudit,
      AppStrings.settingsAudit,
      'مين عمل إيه',
    ),
    (
      Icons.workspace_premium_outlined,
      AppScreen.settingsBilling,
      AppStrings.settingsBilling,
      'الباقة والفواتير',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final SessionController session = AppScope.sessionOf(context);
    final List<(IconData, AppScreen, String, String)> sections = _sections
        .where(((IconData, AppScreen, String, String) section) {
          final AppPermission? needed = section.$2.permission;
          return needed == null || session.can(needed);
        })
        .toList();
    return PermissionGate(
      screen: AppScreen.settingsCompany,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.settingsBarTitle,
            eyebrow: AppStrings.settingsEyebrow,
            headline: AppStrings.settingsCompanyHeadline,
            description: AppStrings.settingsBody,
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
                            i < sections.length;
                            i++
                          ) ...<Widget>[
                            AppSettingsRow(
                              icon: sections[i].$1,
                              title: sections[i].$3,
                              subtitle: sections[i].$4,
                              trailing: Icon(
                                Icons.chevron_left_rounded,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                              onTap: () {},
                            ),
                            if (i != sections.length - 1)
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
