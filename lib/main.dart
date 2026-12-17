import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/di/app_scope.dart';
import 'features/agenda/data/mock_agenda_repository.dart';
import 'features/agenda/domain/usecases/create_appointment.dart';
import 'features/agenda/domain/usecases/get_agenda.dart';
import 'features/projects/data/mock_projects_repository.dart';
import 'features/projects/domain/usecases/get_projects.dart';
import 'features/projects/domain/usecases/get_unit_matches.dart';
import 'features/projects/domain/usecases/get_units.dart';
import 'features/projects/domain/usecases/send_unit_match.dart';
import 'features/auth/data/mock_session_repository.dart';
import 'features/auth/domain/usecases/get_session.dart';
import 'features/auth/domain/usecases/set_role.dart';
import 'features/auth/domain/usecases/sign_in.dart';
import 'core/theme/app_theme_controller.dart';
import 'core/theme/app_theme_scope.dart';
import 'features/auth/presentation/session_controller.dart';
import 'features/conversations/data/mock_conversation_repository.dart';
import 'features/conversations/domain/usecases/get_conversation_thread.dart';
import 'features/conversations/domain/usecases/get_conversations.dart';
import 'features/home/data/mock_home_repository.dart';
import 'features/home/domain/usecases/get_home_overview.dart';
import 'features/leads/data/mock_leads_repository.dart';
import 'features/leads/domain/usecases/get_lead_profile.dart';
import 'features/leads/domain/usecases/get_leads.dart';
import 'features/leads/domain/usecases/get_pipeline.dart';
import 'features/onboarding/data/mock_onboarding_repository.dart';
import 'features/onboarding/domain/usecases/complete_onboarding.dart';
import 'features/onboarding/domain/usecases/get_setup_options.dart';
import 'features/staff/data/mock_staff_repository.dart';
import 'features/staff/domain/usecases/get_employee_profile.dart';
import 'features/today/data/mock_today_repository.dart';
import 'features/today/domain/usecases/get_today_work.dart';

/// Composition root: the only place that knows which implementations exist.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  const MockLeadsRepository leadsRepository = MockLeadsRepository();
  const MockHomeRepository homeRepository = MockHomeRepository();
  const MockConversationRepository conversationRepository =
      MockConversationRepository();
  const MockOnboardingRepository onboardingRepository =
      MockOnboardingRepository();
  const MockStaffRepository staffRepository = MockStaffRepository();
  const MockTodayRepository todayRepository = MockTodayRepository();
  const MockAgendaRepository agendaRepository = MockAgendaRepository();
  const MockProjectsRepository projectsRepository = MockProjectsRepository();
  final MockSessionRepository sessionRepository = MockSessionRepository();

  final SessionController session = SessionController(
    getSession: GetSession(sessionRepository),
    setRole: SetRole(sessionRepository),
    signIn: SignIn(sessionRepository),
  )..load();

  final AppThemeController theme = AppThemeController()..load();

  runApp(
    AppThemeScope(
      controller: theme,
      child: AppScope(
        session: session,
        dependencies: const AppDependencies(
          getHomeOverview: GetHomeOverview(homeRepository),
          getLeads: GetLeads(leadsRepository),
          getLeadProfile: GetLeadProfile(leadsRepository),
          getConversations: GetConversations(conversationRepository),
          getConversationThread: GetConversationThread(conversationRepository),
          getPipeline: GetPipeline(leadsRepository),
          getSetupOptions: GetSetupOptions(onboardingRepository),
          completeOnboarding: CompleteOnboarding(onboardingRepository),
          getEmployeeProfile: GetEmployeeProfile(staffRepository),
          getTodayWork: GetTodayWork(todayRepository),
          getAgenda: GetAgenda(agendaRepository),
          createAppointment: CreateAppointment(agendaRepository),
          getProjects: GetProjects(projectsRepository),
          getUnits: GetUnits(projectsRepository),
          getUnitMatches: GetUnitMatches(projectsRepository),
          sendUnitMatch: SendUnitMatch(projectsRepository),
        ),
        child: const SaknaApp(),
      ),
    ),
  );
}
