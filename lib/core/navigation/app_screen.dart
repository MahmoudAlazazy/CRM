import '../../features/auth/domain/app_permission.dart';

/// Every screen the app can open, with the permission it needs.
///
/// This table is the single source of truth for the route guard; screens do
/// not repeat role checks.
enum AppScreen {
  login,
  register,
  company,
  industry,
  whatsapp,
  team,
  goals,
  assignment,
  ready,
  home,
  todayWork,
  conversations,
  chat,
  changeStage,
  assign,
  leads,
  leadProfile,
  leadCard,
  callResult,
  lossReason,
  pipeline,
  employeeProfile,
  agenda,
  addAppointment,
  projects,
  units,
  unitMatch,
  excelImport,
  notifications,
  customerNotes,
  bookAppointment,
  broadcast,
  broadcastCompose,
  aiAgent,
  aiKnowledge,
  aiAssistant,
  aiUsage,
  automation,
  consoleCompanies,
  consolePlans,
  consoleSignups,
  settingsCompany,
  settingsStaff,
  settingsRoles,
  settingsChannels,
  settingsRouting,
  settingsStages,
  settingsFields,
  settingsReplies,
  settingsNotifications,
  settingsAudit,
  settingsBilling,
  reportFunnel,
  reportSources,
  reportConversations,
  reportResponse,
  reportTeam,
  reportLeaderboard,
  reportDistribution,
  reportLoss,
  reportViewings,
  reportFollowUps,
  reportBroadcast,
  reportCsat,
  reportSla,
  reportAttendance,
  customerHistory,
  account,
}

extension AppScreenPermission on AppScreen {
  /// Null means the screen is open before sign-in.
  AppPermission? get permission => switch (this) {
    AppScreen.login || AppScreen.account => null,
    AppScreen.register ||
    AppScreen.company ||
    AppScreen.industry ||
    AppScreen.whatsapp ||
    AppScreen.team ||
    AppScreen.goals ||
    AppScreen.assignment ||
    AppScreen.ready => AppPermission.onboardingRun,
    AppScreen.home => AppPermission.dashboardView,
    AppScreen.todayWork => AppPermission.todayView,
    AppScreen.conversations ||
    AppScreen.chat => AppPermission.conversationsView,
    AppScreen.changeStage => AppPermission.conversationsChangeStage,
    AppScreen.assign => AppPermission.conversationsAssign,
    AppScreen.leads ||
    AppScreen.leadProfile ||
    AppScreen.leadCard => AppPermission.leadsView,
    AppScreen.callResult || AppScreen.lossReason => AppPermission.leadsEdit,
    AppScreen.pipeline => AppPermission.pipelineView,
    AppScreen.employeeProfile => AppPermission.staffProfileView,
    AppScreen.agenda => AppPermission.agendaView,
    AppScreen.addAppointment => AppPermission.agendaManage,
    AppScreen.projects ||
    AppScreen.units ||
    AppScreen.unitMatch => AppPermission.unitsView,
    AppScreen.excelImport => AppPermission.leadsEdit,
    AppScreen.notifications => AppPermission.dashboardView,
    AppScreen.customerNotes => AppPermission.conversationsView,
    AppScreen.bookAppointment => AppPermission.agendaManage,
    AppScreen.broadcast ||
    AppScreen.broadcastCompose => AppPermission.broadcastSend,
    AppScreen.aiAgent ||
    AppScreen.aiKnowledge ||
    AppScreen.aiAssistant ||
    AppScreen.aiUsage => AppPermission.aiManage,
    AppScreen.automation => AppPermission.automationManage,
    AppScreen.consoleCompanies ||
    AppScreen.consolePlans ||
    AppScreen.consoleSignups => AppPermission.systemConsoleView,
    AppScreen.settingsCompany ||
    AppScreen.settingsStaff ||
    AppScreen.settingsChannels ||
    AppScreen.settingsRouting ||
    AppScreen.settingsStages ||
    AppScreen.settingsFields ||
    AppScreen.settingsReplies ||
    AppScreen.settingsNotifications ||
    AppScreen.settingsAudit => AppPermission.companySettingsManage,
    AppScreen.settingsRoles => AppPermission.teamRolesManage,
    AppScreen.settingsBilling => AppPermission.billingView,
    AppScreen.reportFunnel ||
    AppScreen.reportSources ||
    AppScreen.reportConversations ||
    AppScreen.reportResponse ||
    AppScreen.reportTeam ||
    AppScreen.reportLeaderboard ||
    AppScreen.reportDistribution ||
    AppScreen.reportLoss ||
    AppScreen.reportViewings ||
    AppScreen.reportFollowUps ||
    AppScreen.reportBroadcast ||
    AppScreen.reportCsat ||
    AppScreen.reportSla ||
    AppScreen.reportAttendance => AppPermission.reportsView,
    AppScreen.customerHistory => AppPermission.conversationsView,
  };

  String get label => switch (this) {
    AppScreen.login => 'تسجيل الدخول',
    AppScreen.register => 'إنشاء الحساب',
    AppScreen.company => 'بيانات الشركة',
    AppScreen.industry => 'اختيار المجال',
    AppScreen.whatsapp => 'ربط واتساب',
    AppScreen.team => 'إضافة الفريق',
    AppScreen.goals => 'تحديد الأهداف',
    AppScreen.assignment => 'توزيع الليدز',
    AppScreen.ready => 'الحساب جاهز',
    AppScreen.home => 'الرئيسية',
    AppScreen.todayWork => 'شغل النهارده',
    AppScreen.conversations => 'المحادثات',
    AppScreen.chat => 'الشات',
    AppScreen.changeStage => 'تغيير المرحلة',
    AppScreen.assign => 'التعيين',
    AppScreen.leads => 'العملاء',
    AppScreen.leadProfile => 'صفحة العميل',
    AppScreen.leadCard => 'كارت الليد',
    AppScreen.callResult => 'نتيجة المكالمة',
    AppScreen.lossReason => 'سبب الخسارة',
    AppScreen.pipeline => 'البورد',
    AppScreen.employeeProfile => 'بروفايل الموظف',
    AppScreen.agenda => 'الأجندة',
    AppScreen.addAppointment => 'إضافة ميعاد',
    AppScreen.projects => 'المشاريع',
    AppScreen.units => 'الوحدات',
    AppScreen.unitMatch => 'مطابقة الوحدات',
    AppScreen.excelImport => 'استيراد عملاء',
    AppScreen.notifications => 'الإشعارات',
    AppScreen.customerNotes => 'ملاحظات العميل',
    AppScreen.bookAppointment => 'حجز معاينة',
    AppScreen.broadcast => 'الرسائل الجماعية',
    AppScreen.broadcastCompose => 'رسالة جديدة',
    AppScreen.aiAgent => 'الرد الآلي',
    AppScreen.aiKnowledge => 'قاعدة المعرفة',
    AppScreen.aiAssistant => 'مساعد السيلز',
    AppScreen.aiUsage => 'استخدام الذكاء الاصطناعي',
    AppScreen.automation => 'الأوتوميشن',
    AppScreen.consoleCompanies => 'الشركات المشتركة',
    AppScreen.consolePlans => 'الباقات',
    AppScreen.consoleSignups => 'التسجيلات',
    AppScreen.settingsCompany => 'إعدادات الشركة',
    AppScreen.settingsStaff => 'الموظفين',
    AppScreen.settingsRoles => 'الأدوار والصلاحيات',
    AppScreen.settingsChannels => 'القنوات',
    AppScreen.settingsRouting => 'قواعد التوزيع',
    AppScreen.settingsStages => 'المراحل',
    AppScreen.settingsFields => 'الحقول المخصصة',
    AppScreen.settingsReplies => 'الردود الجاهزة والمهام',
    AppScreen.settingsNotifications => 'الإشعارات',
    AppScreen.settingsAudit => 'سجل المراجعة',
    AppScreen.settingsBilling => 'الاشتراك',
    AppScreen.reportFunnel => 'تقرير المراحل',
    AppScreen.reportSources => 'تقرير الإعلانات والمصادر',
    AppScreen.reportConversations => 'تقرير المحادثات',
    AppScreen.reportResponse => 'تقرير سرعة الرد',
    AppScreen.reportTeam => 'تقرير الفريق',
    AppScreen.reportLeaderboard => 'تقرير الترتيب',
    AppScreen.reportDistribution => 'تقرير التوزيع',
    AppScreen.reportLoss => 'تقرير أسباب الخسارة',
    AppScreen.reportViewings => 'تقرير المعاينات',
    AppScreen.reportFollowUps => 'تقرير المتابعات المتأخرة',
    AppScreen.reportBroadcast => 'تقرير الرسائل الجماعية',
    AppScreen.reportCsat => 'تقرير تقييم العملاء',
    AppScreen.reportSla => 'تقرير سرعة الاستجابة',
    AppScreen.reportAttendance => 'تقرير الحضور',
    AppScreen.customerHistory => 'سجل العميل',
    AppScreen.account => 'حسابي',
  };
}
