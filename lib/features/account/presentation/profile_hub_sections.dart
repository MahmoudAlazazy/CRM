import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/domain/app_permission.dart';
import '../../settings/presentation/settings_audit_screen.dart';
import '../../settings/presentation/settings_company_screen.dart';
import '../../settings/presentation/settings_roles_screen.dart';
import '../../settings/presentation/settings_staff_screen.dart';
import 'coming_soon_screen.dart';

/// One tile of the profile hub: the label, its icon, the permission it needs and
/// the screen it opens.
class HubSection {
  const HubSection({
    required this.label,
    required this.icon,
    required this.eyebrow,
    this.permission,
    this.builder,
  });

  /// A section whose screen has no server route yet: it opens the
  /// "not connected yet" screen instead of invented data.
  const HubSection.soon(this.label, this.icon, this.eyebrow, [this.permission])
      : builder = null;

  final String label;
  final IconData icon;

  /// The group name, shown as the eyebrow on the screen it opens.
  final String eyebrow;

  /// Null means every signed-in person sees it.
  final AppPermission? permission;

  final Widget Function()? builder;
}

class HubGroup {
  const HubGroup({
    required this.title,
    required this.icon,
    required this.tint,
    required this.sections,
  });

  final String title;
  final IconData icon;
  final HubTint tint;
  final List<HubSection> sections;
}

enum HubTint {
  mint,
  blue,
  sand,
  purple;

  Color get color => switch (this) {
    HubTint.mint => AppColors.mintTint,
    HubTint.blue => AppColors.blueTint,
    HubTint.sand => AppColors.sandTint,
    HubTint.purple => AppColors.purpleTint,
  };

  Color get foreground => switch (this) {
    HubTint.mint => AppColors.secondary,
    HubTint.blue => AppColors.blueText,
    HubTint.sand => AppColors.sandText,
    HubTint.purple => AppColors.purpleText,
  };
}

/// The four groups, in the approved order.
const List<HubGroup> profileHubGroups = <HubGroup>[

  HubGroup(
    title: 'الحساب والفريق',
    icon: Icons.groups_outlined,
    tint: HubTint.mint,
    sections: <HubSection>[
      HubSection(
        label: 'الفريق',
        icon: Icons.people_alt_outlined,
        eyebrow: 'الحساب والفريق',
        permission: AppPermission.staffProfileView,
        builder: SettingsStaffScreen.new,
      ),
      HubSection(
        label: 'الأدوار والصلاحيات',
        icon: Icons.admin_panel_settings_outlined,
        eyebrow: 'الحساب والفريق',
        permission: AppPermission.teamRolesManage,
        builder: SettingsRolesScreen.new,
      ),
      HubSection(
        label: 'سجل التدقيق',
        icon: Icons.history_rounded,
        eyebrow: 'الحساب والفريق',
        permission: AppPermission.companySettingsManage,
        builder: SettingsAuditScreen.new,
      ),
      HubSection.soon('الإشعارات', Icons.notifications_none_rounded, 'الحساب والفريق'),
      HubSection.soon('شركات المنصة', Icons.apartment_rounded, 'الحساب والفريق', AppPermission.systemConsoleView),
      HubSection.soon('طلبات الاشتراك', Icons.person_add_alt_1_outlined, 'الحساب والفريق', AppPermission.systemConsoleView),
    ],
  ),
  HubGroup(
    title: 'التقارير',
    icon: Icons.insights_outlined,
    tint: HubTint.blue,
    sections: <HubSection>[
      HubSection.soon('المحادثات', Icons.chat_bubble_outline_rounded, 'التقارير', AppPermission.reportsView),
      HubSection.soon('سرعة الرد', Icons.timer_outlined, 'التقارير', AppPermission.reportsView),
      HubSection.soon('المتصدرين', Icons.emoji_events_outlined, 'التقارير', AppPermission.reportsView),
      HubSection.soon('توزيع الليدز', Icons.pie_chart_outline_rounded, 'التقارير', AppPermission.reportsView),
      HubSection.soon('الخسائر', Icons.trending_down_rounded, 'التقارير', AppPermission.reportsView),
      HubSection.soon('المعاينات', Icons.home_work_outlined, 'التقارير', AppPermission.reportsView),
      HubSection.soon('المتابعات', Icons.event_repeat_outlined, 'التقارير', AppPermission.reportsView),
      HubSection.soon('رضا العميل', Icons.sentiment_satisfied_alt_outlined, 'التقارير', AppPermission.reportsView),
      HubSection.soon('اتفاقية الخدمة', Icons.speed_outlined, 'التقارير', AppPermission.reportsView),
      HubSection.soon('الحضور', Icons.fingerprint_rounded, 'التقارير', AppPermission.reportsView),
      HubSection.soon('البث', Icons.campaign_outlined, 'التقارير', AppPermission.reportsView),
    ],
  ),
  HubGroup(
    title: 'الإعدادات',
    icon: Icons.tune_rounded,
    tint: HubTint.sand,
    sections: <HubSection>[
      HubSection(
        label: 'بيانات الشركة',
        icon: Icons.business_outlined,
        eyebrow: 'الإعدادات',
        permission: AppPermission.companySettingsManage,
        builder: SettingsCompanyScreen.new,
      ),
      HubSection.soon('القنوات', Icons.hub_outlined, 'الإعدادات', AppPermission.companySettingsManage),
      HubSection.soon('توزيع المحادثات', Icons.alt_route_rounded, 'الإعدادات', AppPermission.companySettingsManage),
      HubSection.soon('الردود الجاهزة', Icons.quickreply_outlined, 'الإعدادات', AppPermission.companySettingsManage),
      HubSection.soon('إشعارات الشركة', Icons.notifications_active_outlined, 'الإعدادات', AppPermission.companySettingsManage),
      HubSection.soon('الحقول المخصصة', Icons.view_week_outlined, 'الإعدادات', AppPermission.companySettingsManage),
      HubSection.soon('مراحل البورد', Icons.view_kanban_outlined, 'الإعدادات', AppPermission.companySettingsManage),
      HubSection.soon('الفاتورة والباقات', Icons.receipt_long_outlined, 'الإعدادات', AppPermission.billingView),
    ],
  ),
  HubGroup(
    title: 'الأتمتة والذكاء الاصطناعي',
    icon: Icons.auto_awesome_outlined,
    tint: HubTint.purple,
    sections: <HubSection>[
      HubSection.soon('الأتمتة', Icons.bolt_outlined, 'الأتمتة والذكاء الاصطناعي', AppPermission.automationManage),
      HubSection.soon('الرد الآلي', Icons.smart_toy_outlined, 'الأتمتة والذكاء الاصطناعي', AppPermission.aiManage),
      HubSection.soon('المساعد', Icons.support_agent_rounded, 'الأتمتة والذكاء الاصطناعي', AppPermission.aiManage),
      HubSection.soon('قاعدة المعرفة', Icons.menu_book_outlined, 'الأتمتة والذكاء الاصطناعي', AppPermission.aiManage),
      HubSection.soon('استهلاك الذكاء', Icons.data_usage_rounded, 'الأتمتة والذكاء الاصطناعي', AppPermission.aiManage),
    ],
  ),
];

/// Opens a hub section: its real screen when it has a route, otherwise the
/// "not connected yet" screen.
void openHubSection(BuildContext context, HubSection section) {
  final Widget Function()? builder = section.builder;
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext _) => builder != null
          ? builder()
          : ComingSoonScreen(title: section.label, eyebrow: section.eyebrow),
    ),
  );
}
