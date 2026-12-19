import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/di/app_scope.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';
import 'package:sakna_crm/features/agenda/data/mock_agenda_repository.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/create_appointment.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/get_agenda.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/record_appointment_result.dart';
import 'package:sakna_crm/features/auth/data/mock_session_repository.dart';
import 'package:sakna_crm/features/projects/data/mock_projects_repository.dart';
import 'package:sakna_crm/features/projects/domain/usecases/get_projects.dart';
import 'package:sakna_crm/features/projects/domain/usecases/get_unit_matches.dart';
import 'package:sakna_crm/features/projects/domain/usecases/get_units.dart';
import 'package:sakna_crm/features/projects/domain/usecases/send_unit_match.dart';
import 'package:sakna_crm/features/auth/domain/app_role.dart';
import 'package:sakna_crm/features/auth/domain/usecases/get_session.dart';
import 'package:sakna_crm/features/auth/domain/usecases/set_role.dart';
import 'package:sakna_crm/features/auth/domain/usecases/sign_in.dart';
import 'package:sakna_crm/features/auth/presentation/not_allowed_screen.dart';
import 'package:sakna_crm/features/auth/presentation/session_controller.dart';
import 'package:sakna_crm/features/conversations/data/mock_conversation_data.dart';
import 'package:sakna_crm/features/conversations/data/mock_conversation_repository.dart';
import 'package:sakna_crm/features/conversations/domain/usecases/get_conversation_thread.dart';
import 'package:sakna_crm/features/conversations/domain/usecases/get_conversations.dart';
import 'package:sakna_crm/features/conversations/presentation/chat_screen.dart';
import 'support/mock_home_repository.dart';
import 'package:sakna_crm/features/home/domain/usecases/get_home_overview.dart';
import 'package:sakna_crm/features/leads/data/mock_leads_data.dart';
import 'package:sakna_crm/features/leads/data/mock_leads_repository.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_lead_profile.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_leads.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_pipeline.dart';
import 'package:sakna_crm/features/leads/presentation/lead_detail_screen.dart';
import 'package:sakna_crm/features/leads/presentation/pipeline_screen.dart';
import 'package:sakna_crm/features/onboarding/data/mock_onboarding_repository.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/get_setup_options.dart';
import 'package:sakna_crm/features/staff/data/mock_staff_repository.dart';
import 'package:sakna_crm/features/staff/domain/usecases/get_employee_profile.dart';
import 'package:sakna_crm/features/staff/presentation/employee_profile_screen.dart';
import 'package:sakna_crm/features/today/data/mock_today_repository.dart';
import 'package:sakna_crm/features/today/domain/usecases/get_today_work.dart';
import 'package:sakna_crm/features/today/domain/usecases/set_task_done.dart';

import 'support/load_fonts.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpAs(WidgetTester tester, AppRole role, Widget screen) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final MockSessionRepository repository = MockSessionRepository();
    final SessionController session = SessionController(
      getSession: GetSession(repository),
      setRole: SetRole(repository),
      signIn: SignIn(repository),
      initialRole: role,
    );

    await tester.pumpWidget(
      AppScope(
        session: session,
        dependencies: const AppDependencies(
          getHomeOverview: GetHomeOverview(MockHomeRepository()),
          getLeads: GetLeads(MockLeadsRepository()),
          getLeadProfile: GetLeadProfile(MockLeadsRepository()),
          getConversations: GetConversations(MockConversationRepository()),
          getConversationThread: GetConversationThread(
            MockConversationRepository(),
          ),
          getPipeline: GetPipeline(MockLeadsRepository()),
          getSetupOptions: GetSetupOptions(MockOnboardingRepository()),
          completeOnboarding: CompleteOnboarding(MockOnboardingRepository()),
          getEmployeeProfile: GetEmployeeProfile(MockStaffRepository()),
          getTodayWork: GetTodayWork(MockTodayRepository()),
          setTaskDone: SetTaskDone(MockTodayRepository()),
          getAgenda: GetAgenda(MockAgendaRepository()),
          createAppointment: CreateAppointment(MockAgendaRepository()),
          recordAppointmentResult: RecordAppointmentResult(MockAgendaRepository()),
          getProjects: GetProjects(MockProjectsRepository()),
          getUnits: GetUnits(MockProjectsRepository()),
          getUnitMatches: GetUnitMatches(MockProjectsRepository()),
          sendUnitMatch: SendUnitMatch(MockProjectsRepository()),
        ),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(AppPalette.burgundy),
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  const Widget leadDetail = LeadDetailScreen(lead: MockLeadsData.mariamLead);
  const Widget chat = ChatScreen(
    conversation: MockConversationData.mariamConversation,
  );

  group('inner screens follow permissions', () {
    testWidgets('sales opens the lead page', (WidgetTester tester) async {
      await pumpAs(tester, AppRole.sales, leadDetail);
      expect(find.byType(NotAllowedScreen), findsNothing);
    });

    testWidgets('system owner cannot open the lead page', (
      WidgetTester tester,
    ) async {
      await pumpAs(tester, AppRole.systemOwner, leadDetail);
      expect(find.byType(NotAllowedScreen), findsOneWidget);
    });

    testWidgets('sales opens the chat', (WidgetTester tester) async {
      await pumpAs(tester, AppRole.sales, chat);
      expect(find.byType(NotAllowedScreen), findsNothing);
    });

    testWidgets('system owner cannot open the chat', (
      WidgetTester tester,
    ) async {
      await pumpAs(tester, AppRole.systemOwner, chat);
      expect(find.byType(NotAllowedScreen), findsOneWidget);
    });

    testWidgets('assistant opens the board', (WidgetTester tester) async {
      await pumpAs(tester, AppRole.assistant, const PipelineScreen());
      expect(find.byType(NotAllowedScreen), findsNothing);
    });

    testWidgets('system owner cannot open the board', (
      WidgetTester tester,
    ) async {
      await pumpAs(tester, AppRole.systemOwner, const PipelineScreen());
      expect(find.byType(NotAllowedScreen), findsOneWidget);
    });

    testWidgets('manager opens the employee profile', (
      WidgetTester tester,
    ) async {
      await pumpAs(tester, AppRole.teamManager, const EmployeeProfileScreen());
      expect(find.byType(NotAllowedScreen), findsNothing);
    });

    testWidgets('sales cannot open the employee profile', (
      WidgetTester tester,
    ) async {
      await pumpAs(tester, AppRole.sales, const EmployeeProfileScreen());
      expect(find.byType(NotAllowedScreen), findsOneWidget);
    });
  });

  group('chat actions follow permissions', () {
    testWidgets('assistant gets not-allowed for assign', (
      WidgetTester tester,
    ) async {
      await pumpAs(tester, AppRole.assistant, chat);
      await tester.tap(find.text('تعيين'));
      await tester.pumpAndSettle();
      expect(find.byType(NotAllowedScreen), findsOneWidget);
    });

    testWidgets('sales gets not-allowed for assign', (
      WidgetTester tester,
    ) async {
      await pumpAs(tester, AppRole.sales, chat);
      await tester.tap(find.text('تعيين'));
      await tester.pumpAndSettle();
      expect(find.byType(NotAllowedScreen), findsOneWidget);
    });
  });
}
