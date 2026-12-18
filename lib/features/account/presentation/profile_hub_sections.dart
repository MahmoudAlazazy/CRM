import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/domain/app_permission.dart';
import '../../automation/presentation/automation_screen.dart';
import '../../ai/presentation/ai_knowledge_screen.dart';
import '../../settings/presentation/settings_audit_screen.dart';
import '../../settings/presentation/settings_company_screen.dart';
import '../../settings/presentation/settings_roles_screen.dart';
import '../../settings/presentation/settings_staff_screen.dart';
import '../../console/presentation/console_companies_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../reports/presentation/report_attendance_screen.dart';
import '../../reports/presentation/report_broadcast_screen.dart';
import '../../reports/presentation/report_conversations_screen.dart';
import '../../reports/presentation/report_csat_screen.dart';
import '../../reports/presentation/report_distribution_screen.dart';
import '../../reports/presentation/report_followups_screen.dart';
import '../../reports/presentation/report_leaderboard_screen.dart';
import '../../reports/presentation/report_loss_screen.dart';
import '../../reports/presentation/report_response_screen.dart';
import '../../reports/presentation/report_sla_screen.dart';
import '../../reports/presentation/report_viewings_screen.dart';
import '../../settings/presentation/settings_billing_screen.dart';
import '../../settings/presentation/settings_channels_screen.dart';
import '../../settings/presentation/settings_fields_screen.dart';
import '../../settings/presentation/settings_notifications_screen.dart';
import '../../settings/presentation/settings_replies_screen.dart';
import '../../settings/presentation/settings_routing_screen.dart';
import '../../settings/presentation/settings_stages_screen.dart';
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
final List<HubGroup> profileHubGroups = <HubGroup>[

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
      HubSection(label: 'الإشعارات', icon: Icons.notifications_none_rounded, eyebrow: 'الحساب والفريق', builder: () => const NotificationsScreen()),
      HubSection(label: 'شركات المنصة', icon: Icons.apartment_rounded, eyebrow: 'الحساب والفريق', permission: AppPermission.systemConsoleView, builder: () => const ConsoleCompaniesScreen()),
      HubSection(label: 'طلبات الاشتراك', icon: Icons.person_add_alt_1_outlined, eyebrow: 'الحساب والفريق', permission: AppPermission.systemConsoleView, builder: () => const ConsoleCompaniesScreen()),
    ],
  ),
  HubGroup(
    title: 'التقارير',
    icon: Icons.insights_outlined,
    tint: HubTint.blue,
    sections: <HubSection>[
      HubSection(label: 'المحادثات', icon: Icons.chat_bubble_outline_rounded, eyebrow: 'التقارير', permission: AppPermission.reportsView, builder: () => const ReportConversationsScreen()),
      HubSection(label: 'سرعة الرد', icon: Icons.timer_outlined, eyebrow: 'التقارير', permission: AppPermission.reportsView, builder: () => const ReportResponseScreen()),
      HubSection(label: 'المتصدرين', icon: Icons.emoji_events_outlined, eyebrow: 'التقارير', permission: AppPermission.reportsView, builder: () => const ReportLeaderboardScreen()),
      HubSection(label: 'توزيع الليدز', icon: Icons.pie_chart_outline_rounded, eyebrow: 'التقارير', permission: AppPermission.reportsView, builder: () => const ReportDistributionScreen()),
      HubSection(label: 'الخسائر', icon: Icons.trending_down_rounded, eyebrow: 'التقارير', permission: AppPermission.reportsView, builder: () => const ReportLossScreen()),
      HubSection(label: 'المعاينات', icon: Icons.home_work_outlined, eyebrow: 'التقارير', permission: AppPermission.reportsView, builder: () => const ReportViewingsScreen()),
      HubSection(label: 'المتابعات', icon: Icons.event_repeat_outlined, eyebrow: 'التقارير', permission: AppPermission.reportsView, builder: () => const ReportFollowUpsScreen()),
      HubSection(label: 'رضا العميل', icon: Icons.sentiment_satisfied_alt_outlined, eyebrow: 'التقارير', permission: AppPermission.reportsView, builder: () => const ReportCsatScreen()),
      HubSection(label: 'اتفاقية الخدمة', icon: Icons.speed_outlined, eyebrow: 'التقارير', permission: AppPermission.reportsView, builder: () => const ReportSlaScreen()),
      HubSection(label: 'الحضور', icon: Icons.fingerprint_rounded, eyebrow: 'التقارير', permission: AppPermission.reportsView, builder: () => const ReportAttendanceScreen()),
      HubSection(label: 'البث', icon: Icons.campaign_outlined, eyebrow: 'التقارير', permission: AppPermission.reportsView, builder: () => const ReportBroadcastScreen()),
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
      HubSection(label: 'القنوات', icon: Icons.hub_outlined, eyebrow: 'الإعدادات', permission: AppPermission.companySettingsManage, builder: () => const SettingsChannelsScreen()),
      HubSection(label: 'توزيع المحادثات', icon: Icons.alt_route_rounded, eyebrow: 'الإعدادات', permission: AppPermission.companySettingsManage, builder: () => const SettingsRoutingScreen()),
      HubSection(label: 'الردود الجاهزة', icon: Icons.quickreply_outlined, eyebrow: 'الإعدادات', permission: AppPermission.companySettingsManage, builder: () => const SettingsRepliesScreen()),
      HubSection(label: 'إشعارات الشركة', icon: Icons.notifications_active_outlined, eyebrow: 'الإعدادات', permission: AppPermission.companySettingsManage, builder: () => const SettingsNotificationsScreen()),
      HubSection(label: 'الحقول المخصصة', icon: Icons.view_week_outlined, eyebrow: 'الإعدادات', permission: AppPermission.companySettingsManage, builder: () => const SettingsFieldsScreen()),
      HubSection(label: 'مراحل البورد', icon: Icons.view_kanban_outlined, eyebrow: 'الإعدادات', permission: AppPermission.companySettingsManage, builder: () => const SettingsStagesScreen()),
      HubSection(label: 'الفاتورة والباقات', icon: Icons.receipt_long_outlined, eyebrow: 'الإعدادات', permission: AppPermission.billingView, builder: () => const SettingsBillingScreen()),
    ],
  ),
  HubGroup(
    title: 'الأتمتة والذكاء الاصطناعي',
    icon: Icons.auto_awesome_outlined,
    tint: HubTint.purple,
    sections: <HubSection>[
      HubSection(
        label: 'الأتمتة',
        icon: Icons.bolt_outlined,
        eyebrow: 'الأتمتة والذكاء الاصطناعي',
        permission: AppPermission.automationManage,
        builder: () => const AutomationScreen(),
      ),
      HubSection.soon('الرد الآلي', Icons.smart_toy_outlined, 'الأتمتة والذكاء الاصطناعي', AppPermission.aiManage),
      HubSection.soon('المساعد', Icons.support_agent_rounded, 'الأتمتة والذكاء الاصطناعي', AppPermission.aiManage),
      HubSection(
        label: 'قاعدة المعرفة',
        icon: Icons.menu_book_outlined,
        eyebrow: 'الأتمتة والذكاء الاصطناعي',
        permission: AppPermission.aiManage,
        builder: () => const AiKnowledgeScreen(),
      ),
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
