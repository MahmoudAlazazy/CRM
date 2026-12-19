import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../features/console/data/api_console_repository.dart';
import '../../features/conversations/data/api_conversation_repository.dart';

import '../../features/agenda/domain/usecases/create_appointment.dart';
import '../../features/account/domain/my_profile.dart';
import '../../features/settings/domain/audit_row.dart';
import '../../features/settings/domain/team_summary.dart';
import '../../features/settings/domain/staff_row.dart';
import '../../features/agenda/domain/usecases/record_appointment_result.dart';
import '../../features/agenda/domain/usecases/get_agenda.dart';
import '../../features/auth/presentation/session_controller.dart';
import '../../features/auth/domain/usecases/request_password_reset.dart';
import '../../features/auth/domain/usecases/reset_password.dart';
import '../../features/settings/domain/usecases/get_billing_overview.dart';
import '../../features/settings/domain/usecases/request_plan.dart';
import '../../features/projects/domain/usecases/get_projects.dart';
import '../../features/projects/domain/usecases/get_unit_matches.dart';
import '../../features/projects/domain/usecases/get_units.dart';
import '../../features/projects/domain/usecases/send_unit_match.dart';
import '../../features/conversations/domain/usecases/get_conversation_thread.dart';
import '../../features/conversations/domain/usecases/get_conversations.dart';
import '../../features/home/domain/usecases/get_home_overview.dart';
import '../../features/leads/domain/usecases/get_lead_profile.dart';
import '../../features/leads/domain/usecases/get_leads.dart';
import '../../features/leads/domain/usecases/get_pipeline.dart';
import '../../features/onboarding/domain/usecases/complete_onboarding.dart';
import '../../features/onboarding/domain/usecases/get_plans.dart';
import '../../features/onboarding/domain/usecases/get_setup_options.dart';
import '../../features/onboarding/domain/usecases/resend_signup.dart';
import '../../features/onboarding/domain/usecases/start_signup.dart';
import '../../features/onboarding/domain/usecases/verify_signup.dart';
import '../../features/staff/domain/usecases/get_employee_profile.dart';
import '../../features/today/domain/usecases/get_today_work.dart';
import '../../features/today/domain/usecases/set_task_done.dart';

/// Use cases available to the presentation layer.
///
/// Screens never construct a repository or a data source: they read the use
/// cases from here, and only the composition root (`main.dart`) wires the
/// concrete implementations.
class AppDependencies {
  const AppDependencies({
    required this.getHomeOverview,
    required this.getLeads,
    required this.getLeadProfile,
    required this.getConversations,
    required this.getConversationThread,
    required this.getPipeline,
    required this.getSetupOptions,
    this.getPlans,
    this.createRole,
    this.inviteStaff,
    this.loadStaff,
    this.loadAudit,
    this.loadMyProfile,
    this.updateMyProfile,
    this.uploadMyAvatar,
    this.changeMyPassword,
    this.loadAvatarBytes,
    this.loadTeams,
    this.createTeam,
    this.deleteTeam,
    this.addTeamMember,
    this.removeTeamMember,
    this.loadTeamCandidates,
    this.createStage,
    this.addTask,
    this.createReply,
    this.createField,
    this.loadLogo,
    this.uploadLogo,
    this.loadBranches,
    this.addBranch,
    this.deleteBranch,
    this.console,
    this.conversations,
    this.createProject,
    required this.completeOnboarding,
    required this.getEmployeeProfile,
    required this.getTodayWork,
    required this.setTaskDone,
    required this.getAgenda,
    required this.createAppointment,
    required this.recordAppointmentResult,
    required this.getProjects,
    required this.getUnits,
    required this.getUnitMatches,
    required this.sendUnitMatch,
    this.requestPasswordReset,
    this.resetPassword,
    this.getBillingOverview,
    this.requestPlan,
    this.startSignup,
    this.verifySignup,
    this.resendSignup,
  });

  final GetHomeOverview getHomeOverview;
  final GetLeads getLeads;
  final GetLeadProfile getLeadProfile;
  final GetConversations getConversations;
  final GetConversationThread getConversationThread;
  final GetPipeline getPipeline;
  final GetSetupOptions getSetupOptions;

  /// The plan catalogue for the signup step; absent in screens that never show it.
  final GetPlans? getPlans;

  /// Team administration: absent in screens that never add a role or invite.
  final Future<void> Function(String name, String? description)? createRole;
  final Future<void> Function(String email, String roleKey)? inviteStaff;
  final Future<List<StaffRow>> Function()? loadStaff;
  final Future<List<AuditRow>> Function({String? entityType, DateTime? from})?
      loadAudit;

  /// The signed-in person's own profile.
  final Future<MyProfile> Function()? loadMyProfile;
  final Future<MyProfile> Function({String? fullName, String? phone, String? email})?
      updateMyProfile;
  final Future<String> Function(Uint8List bytes, String mimeType)? uploadMyAvatar;
  final Future<void> Function(String current, String next)? changeMyPassword;
  final Future<Uint8List> Function(String path)? loadAvatarBytes;

  /// Sales teams and the people who can join them.
  final Future<List<TeamSummary>> Function()? loadTeams;
  final Future<void> Function(String name, String? managerMembershipId)?
      createTeam;
  final Future<void> Function(String teamId)? deleteTeam;
  final Future<void> Function(String teamId, String membershipId)? addTeamMember;
  final Future<void> Function(String teamId, String membershipId)?
      removeTeamMember;
  final Future<List<TeamCandidate>> Function()? loadTeamCandidates;
  final Future<void> Function(String name)? createStage;
  final Future<void> Function(String title)? addTask;
  final Future<void> Function(String title, String body)? createReply;
  final Future<void> Function(String labelAr)? createField;

  /// Company settings that live on the server.
  final Future<Uint8List?> Function()? loadLogo;
  final Future<void> Function(Uint8List bytes)? uploadLogo;
  final Future<List<(String, String)>> Function()? loadBranches;
  final Future<void> Function(String name)? addBranch;
  final Future<void> Function(String id)? deleteBranch;

  /// The platform console, when the signed-in person is the platform owner.
  final ApiConsoleRepository? console;

  /// The inbox, when replies go to the server.
  final ApiConversationRepository? conversations;

  /// Creates a project on the server.
  final Future<void> Function(String name, String city)? createProject;
  final CompleteOnboarding completeOnboarding;
  final GetEmployeeProfile getEmployeeProfile;
  final GetTodayWork getTodayWork;
  final SetTaskDone setTaskDone;
  final GetAgenda getAgenda;
  final CreateAppointment createAppointment;
  final RecordAppointmentResult recordAppointmentResult;
  final GetProjects getProjects;
  final GetUnits getUnits;
  final GetUnitMatches getUnitMatches;
  final SendUnitMatch sendUnitMatch;

  /// Forgot / reset password, public endpoints used before sign-in.
  final RequestPasswordReset? requestPasswordReset;
  final ResetPassword? resetPassword;

  /// The settings billing screen: the company's subscription and plan requests.
  final GetBillingOverview? getBillingOverview;
  final RequestPlan? requestPlan;

  /// Signup with an emailed confirmation code.
  final StartSignup? startSignup;
  final VerifySignup? verifySignup;
  final ResendSignup? resendSignup;
}

/// Provides the use cases and the active session down the widget tree.
class AppScope extends InheritedWidget {
  const AppScope({
    required this.dependencies,
    required this.session,
    required super.child,
    super.key,
  });

  final AppDependencies dependencies;
  final SessionController session;

  static AppScope _scopeOf(BuildContext context) {
    final AppScope? scope = context
        .dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget');
    return scope!;
  }

  static AppDependencies of(BuildContext context) =>
      _scopeOf(context).dependencies;

  /// The dependencies when a scope is above this widget, null otherwise; for
  /// widgets that also render inside design mockups.
  static AppDependencies? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppScope>()
      ?.dependencies;

  static SessionController sessionOf(BuildContext context) =>
      _scopeOf(context).session;

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      oldWidget.dependencies != dependencies || oldWidget.session != session;
}
