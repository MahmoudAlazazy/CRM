import 'app_permission.dart';

/// Who is signed in. Each role owns a fixed bundle of permissions.
enum AppRole { assistant, sales, teamManager, companyOwner, systemOwner }

/// The permissions every role carries. This is the only place a role decides
/// anything; the rest of the app asks about permissions.
extension AppRolePermissions on AppRole {
  Set<AppPermission> get permissions => switch (this) {
    AppRole.assistant => const <AppPermission>{
      AppPermission.todayView,
      AppPermission.conversationsView,
      AppPermission.conversationsReply,
      AppPermission.leadsView,
      AppPermission.pipelineView,
      AppPermission.unitsView,
      AppPermission.agendaView,
    },
    AppRole.sales => const <AppPermission>{
      AppPermission.todayView,
      AppPermission.conversationsView,
      AppPermission.conversationsReply,
      AppPermission.conversationsChangeStage,
      AppPermission.leadsView,
      AppPermission.pipelineView,
      AppPermission.unitsView,
      AppPermission.agendaView,
      AppPermission.agendaManage,
    },
    AppRole.teamManager => const <AppPermission>{
      AppPermission.todayView,
      AppPermission.conversationsView,
      AppPermission.conversationsReply,
      AppPermission.conversationsChangeStage,
      AppPermission.conversationsAssign,
      AppPermission.leadsView,
      AppPermission.leadsEdit,
      AppPermission.leadsImport,
      AppPermission.pipelineView,
      AppPermission.unitsView,
      AppPermission.agendaView,
      AppPermission.agendaManage,
      AppPermission.dashboardView,
      AppPermission.staffProfileView,
      AppPermission.reportsView,
      AppPermission.broadcastSend,
      AppPermission.automationManage,
      AppPermission.aiManage,
      AppPermission.companySettingsManage,
    },
    AppRole.companyOwner => const <AppPermission>{
      AppPermission.todayView,
      AppPermission.conversationsView,
      AppPermission.conversationsReply,
      AppPermission.conversationsChangeStage,
      AppPermission.conversationsAssign,
      AppPermission.leadsView,
      AppPermission.leadsEdit,
      AppPermission.leadsImport,
      AppPermission.pipelineView,
      AppPermission.unitsView,
      AppPermission.agendaView,
      AppPermission.agendaManage,
      AppPermission.dashboardView,
      AppPermission.staffProfileView,
      AppPermission.reportsView,
      AppPermission.broadcastSend,
      AppPermission.automationManage,
      AppPermission.aiManage,
      AppPermission.companySettingsManage,
      AppPermission.billingView,
      AppPermission.teamRolesManage,
      AppPermission.onboardingRun,
    },
    AppRole.systemOwner => const <AppPermission>{
      AppPermission.systemConsoleView,
    },
  };

  bool can(AppPermission permission) => permissions.contains(permission);

  String get label => switch (this) {
    AppRole.assistant => 'مساعد',
    AppRole.sales => 'سيلز',
    AppRole.teamManager => 'مدير فريق',
    AppRole.companyOwner => 'صاحب الشركة',
    AppRole.systemOwner => 'صاحب السيستم',
  };
}
