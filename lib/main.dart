import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'app.dart';
import 'core/api/api_client.dart';
import 'core/config/app_config.dart';
import 'core/di/app_scope.dart';
import 'core/storage/token_store.dart';
import 'core/theme/app_theme_controller.dart';
import 'core/theme/app_theme_scope.dart';
import 'features/agenda/data/api_agenda_repository.dart';
import 'features/agenda/domain/usecases/create_appointment.dart';
import 'features/agenda/domain/usecases/get_agenda.dart';
import 'features/agenda/domain/usecases/record_appointment_result.dart';
import 'features/auth/data/api_password_reset_repository.dart';
import 'features/auth/data/api_session_repository.dart';
import 'features/auth/domain/usecases/get_session.dart';
import 'features/auth/domain/usecases/set_role.dart';
import 'features/auth/domain/usecases/sign_in.dart';
import 'features/auth/domain/usecases/sign_out.dart';
import 'features/auth/presentation/landing_screen.dart';
import 'features/auth/domain/usecases/request_password_reset.dart';
import 'features/auth/domain/usecases/reset_password.dart';
import 'features/auth/presentation/session_controller.dart';
import 'features/conversations/data/api_conversation_repository.dart';
import 'features/conversations/domain/usecases/get_conversation_thread.dart';
import 'features/conversations/domain/usecases/get_conversations.dart';
import 'features/home/data/api_home_repository.dart';
import 'features/home/domain/usecases/get_home_overview.dart';
import 'features/leads/data/api_leads_repository.dart';
import 'features/leads/domain/usecases/get_lead_profile.dart';
import 'features/leads/domain/usecases/get_leads.dart';
import 'features/leads/domain/usecases/get_pipeline.dart';
import 'features/onboarding/data/api_billing_repository.dart';
import 'features/onboarding/data/api_onboarding_repository.dart';
import 'features/onboarding/domain/usecases/get_plans.dart';
import 'features/console/data/api_console_repository.dart';
import 'features/settings/data/api_team_repository.dart';
import 'features/settings/data/api_teams_repository.dart';
import 'features/account/data/api_profile_repository.dart';
import 'features/settings/domain/usecases/get_billing_overview.dart';
import 'features/settings/domain/usecases/request_plan.dart';
import 'features/onboarding/domain/usecases/complete_onboarding.dart';
import 'features/onboarding/domain/usecases/get_setup_options.dart';
import 'features/onboarding/domain/usecases/resend_signup.dart';
import 'features/onboarding/domain/usecases/start_signup.dart';
import 'features/onboarding/domain/usecases/verify_signup.dart';
import 'features/projects/data/api_projects_repository.dart';
import 'features/projects/domain/usecases/get_projects.dart';
import 'features/projects/domain/usecases/get_unit_matches.dart';
import 'features/projects/domain/usecases/get_units.dart';
import 'features/projects/domain/usecases/send_unit_match.dart';
import 'features/staff/data/mock_staff_repository.dart';
import 'features/staff/domain/usecases/get_employee_profile.dart';
import 'features/today/data/api_today_repository.dart';
import 'features/today/domain/usecases/get_today_work.dart';
import 'features/today/domain/usecases/set_task_done.dart';

/// Composition root: the only place that knows which implementations exist.
/// The API address comes from the build (`--dart-define=SAKNA_API_URL=...`), never
/// from a constant in the code: see [AppConfig]. For a device on the same Wi-Fi as
/// the development machine use `http://<machine-ip>:3000/api/v1`; for the deployed
/// server use its public https address.

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  await AppConfig.loadSaved();
  final ApiClient apiClient = ApiClient(baseUrl: AppConfig.apiBaseUrl);
  final ApiSessionRepository sessionRepository = ApiSessionRepository(
    client: apiClient,
    tokenStore: SecureTokenStore(),
  );
  final ApiLeadsRepository leadsRepository = ApiLeadsRepository(apiClient);
  final ApiPasswordResetRepository passwordResetRepository =
      ApiPasswordResetRepository(apiClient);
  final ApiBillingRepository billingRepository =
      ApiBillingRepository(apiClient);
  final ApiTeamRepository teamRepository = ApiTeamRepository(apiClient);
  final ApiTeamsRepository teamsRepository = ApiTeamsRepository(apiClient);
  final ApiProfileRepository profileRepository = ApiProfileRepository(apiClient);
  final ApiConsoleRepository consoleRepository = ApiConsoleRepository(apiClient);
  final ApiHomeRepository homeRepository = ApiHomeRepository(apiClient);
  final ApiConversationRepository conversationRepository =
      ApiConversationRepository(apiClient);
  final ApiOnboardingRepository onboardingRepository = ApiOnboardingRepository(
    client: apiClient,
  );
  const MockStaffRepository staffRepository = MockStaffRepository();
  final ApiTodayRepository todayRepository = ApiTodayRepository(apiClient);
  final ApiAgendaRepository agendaRepository = ApiAgendaRepository(apiClient);
  final ApiProjectsRepository projectsRepository = ApiProjectsRepository(apiClient);

  final SessionController session = SessionController(
    getSession: GetSession(sessionRepository),
    setRole: SetRole(sessionRepository),
    signIn: SignIn(sessionRepository),
    signOutAction: SignOut(sessionRepository),
  );

  // A stored, still-valid session opens straight into the app.
  await session.load();
  final bool signedIn = session.isSignedIn;

  final AppThemeController theme = AppThemeController()..load();

  runApp(
    AppThemeScope(
      controller: theme,
      child: AppScope(
        session: session,
        dependencies: AppDependencies(
          getHomeOverview: GetHomeOverview(homeRepository),
          getLeads: GetLeads(leadsRepository),
          getLeadProfile: GetLeadProfile(leadsRepository),
          getConversations: GetConversations(conversationRepository),
          getConversationThread: GetConversationThread(conversationRepository),
          getPipeline: GetPipeline(leadsRepository),
          getSetupOptions: GetSetupOptions(onboardingRepository),
          completeOnboarding: CompleteOnboarding(onboardingRepository),
          startSignup: StartSignup(onboardingRepository),
          verifySignup: VerifySignup(onboardingRepository),
          resendSignup: ResendSignup(onboardingRepository),
          getEmployeeProfile: const GetEmployeeProfile(staffRepository),
          getTodayWork: GetTodayWork(todayRepository),
          setTaskDone: SetTaskDone(todayRepository),
          getAgenda: GetAgenda(agendaRepository),
          createAppointment: CreateAppointment(agendaRepository),
          recordAppointmentResult: RecordAppointmentResult(agendaRepository),
          getProjects: GetProjects(projectsRepository),
          getUnits: GetUnits(projectsRepository),
          getUnitMatches: GetUnitMatches(projectsRepository),
          sendUnitMatch: SendUnitMatch(projectsRepository),
          getPlans: GetPlans(billingRepository),
          createRole: (String name, String? description) =>
              teamRepository.createRole(name: name, description: description),
          inviteStaff: (String email, String roleKey) =>
              teamRepository.invite(email: email, roleKey: roleKey),
          loadStaff: teamRepository.fetchStaff,
          loadAudit: teamRepository.fetchAudit,
          loadMyProfile: profileRepository.fetch,
          updateMyProfile:
              ({String? fullName, String? phone, String? email}) =>
                  profileRepository.update(
                    fullName: fullName,
                    phone: phone,
                    email: email,
                  ),
          uploadMyAvatar: profileRepository.uploadAvatar,
          changeMyPassword: profileRepository.changePassword,
          loadAvatarBytes: apiClient.getBytes,
          loadTeams: teamsRepository.fetchTeams,
          createTeam: (String name, String? managerMembershipId) =>
              teamsRepository.createTeam(
                name,
                managerMembershipId: managerMembershipId,
              ),
          deleteTeam: teamsRepository.deleteTeam,
          addTeamMember: teamsRepository.addMember,
          removeTeamMember: teamsRepository.removeMember,
          loadTeamCandidates: teamsRepository.fetchCandidates,
          createStage: (String name) => teamRepository.createStage(name),
          addTask: (String title) => teamRepository.createTask(title),
          createReply: (String title, String body) =>
              teamRepository.createReply(title: title, body: body),
          createField: (String labelAr) => teamRepository.createField(labelAr),
          loadLogo: teamRepository.logo,
          uploadLogo: (Uint8List bytes) => teamRepository.uploadLogo(bytes),
          loadBranches: teamRepository.branches,
          addBranch: (String name) => teamRepository.addBranch(name),
          deleteBranch: (String id) => teamRepository.deleteBranch(id),
          console: consoleRepository,
          conversations: conversationRepository,
          createProject: projectsRepository.createProject,
          getBillingOverview: GetBillingOverview(billingRepository),
          requestPlan: RequestPlan(billingRepository),
          requestPasswordReset: RequestPasswordReset(passwordResetRepository),
          resetPassword: ResetPassword(passwordResetRepository),
        ),
        child: SaknaApp(
          initialScreen: signedIn ? landingScreenFor(session.session) : null,
        ),
      ),
    ),
  );
}
