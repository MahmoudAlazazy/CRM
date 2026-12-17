/// One capability in the product.
///
/// Screens ask for a permission; they never check a role. Roles are just
/// bundles of these permissions.
enum AppPermission {
  // Daily work.
  todayView,

  // Conversations.
  conversationsView,
  conversationsReply,
  conversationsChangeStage,
  conversationsAssign,

  // Leads and units.
  leadsView,
  leadsEdit,
  leadsImport,
  pipelineView,
  unitsView,

  // Agenda.
  agendaView,
  agendaManage,

  // Management.
  dashboardView,
  staffProfileView,
  reportsView,
  broadcastSend,
  automationManage,
  aiManage,

  // Company settings. The owner's own company, never the platform.
  companySettingsManage,
  billingView,
  teamRolesManage,

  // Platform owner.
  systemConsoleView,

  // Company setup.
  onboardingRun,
}

/// Arabic names for the permissions, used when the app has to explain a
/// missing permission to a person.
extension AppPermissionLabel on AppPermission {
  String get label => switch (this) {
    AppPermission.todayView => 'شغل النهارده',
    AppPermission.conversationsView => 'المحادثات',
    AppPermission.conversationsReply => 'الرد على المحادثات',
    AppPermission.conversationsChangeStage => 'تغيير مرحلة العميل',
    AppPermission.conversationsAssign => 'تعيين المحادثات',
    AppPermission.leadsView => 'العملاء',
    AppPermission.leadsEdit => 'تعديل بيانات العملاء',
    AppPermission.leadsImport => 'استيراد العملاء',
    AppPermission.pipelineView => 'البورد',
    AppPermission.unitsView => 'المشاريع والوحدات',
    AppPermission.agendaView => 'الأجندة',
    AppPermission.agendaManage => 'إدارة الأجندة',
    AppPermission.dashboardView => 'لوحة التحكم',
    AppPermission.staffProfileView => 'بروفايل الموظف',
    AppPermission.reportsView => 'التقارير',
    AppPermission.broadcastSend => 'الرسائل الجماعية',
    AppPermission.automationManage => 'الأوتوميشن',
    AppPermission.aiManage => 'الذكاء الاصطناعي',
    AppPermission.companySettingsManage => 'إعدادات الشركة',
    AppPermission.billingView => 'الاشتراك',
    AppPermission.teamRolesManage => 'الأدوار والصلاحيات',
    AppPermission.systemConsoleView => 'لوحة صاحب السيستم',
    AppPermission.onboardingRun => 'تجهيز الشركة',
  };
}
