import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/features/settings/presentation/settings_company_screen.dart';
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
import 'package:sakna_crm/features/auth/presentation/login_screen.dart';
import 'package:sakna_crm/features/auth/presentation/not_allowed_screen.dart';
import 'package:sakna_crm/features/auth/presentation/session_controller.dart';
import 'package:sakna_crm/core/navigation/app_screen.dart';
import 'package:sakna_crm/features/conversations/data/mock_conversation_data.dart';
import 'package:sakna_crm/features/conversations/data/mock_conversation_repository.dart';
import 'package:sakna_crm/features/conversations/domain/usecases/get_conversation_thread.dart';
import 'package:sakna_crm/features/conversations/domain/usecases/get_conversations.dart';
import 'package:sakna_crm/features/conversations/presentation/chat_screen.dart';
import 'package:sakna_crm/features/conversations/presentation/conversations_screen.dart';
import 'package:sakna_crm/features/home/data/mock_home_repository.dart';
import 'package:sakna_crm/features/home/domain/usecases/get_home_overview.dart';
import 'package:sakna_crm/features/home/presentation/home_screen.dart';
import 'package:sakna_crm/features/leads/data/mock_leads_data.dart';
import 'package:sakna_crm/features/leads/data/mock_leads_repository.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_lead_profile.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_leads.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_pipeline.dart';
import 'package:sakna_crm/features/leads/presentation/lead_detail_screen.dart';
import 'package:sakna_crm/features/leads/presentation/leads_screen.dart';
import 'package:sakna_crm/features/leads/presentation/pipeline_screen.dart';
import 'package:sakna_crm/features/onboarding/data/mock_onboarding_data.dart';
import 'package:sakna_crm/features/onboarding/data/mock_onboarding_repository.dart';
import 'package:sakna_crm/features/onboarding/domain/onboarding_draft.dart';
import 'package:sakna_crm/features/onboarding/domain/setup_options.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/get_setup_options.dart';
import 'package:sakna_crm/features/onboarding/presentation/assignment_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/company_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/goals_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/industry_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/ready_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/register_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/team_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/whatsapp_screen.dart';
import 'package:sakna_crm/features/staff/data/mock_staff_repository.dart';
import 'package:sakna_crm/features/staff/domain/usecases/get_employee_profile.dart';
import 'package:sakna_crm/features/staff/presentation/employee_profile_screen.dart';
import 'package:sakna_crm/features/today/data/mock_today_repository.dart';
import 'package:sakna_crm/features/today/domain/usecases/get_today_work.dart';
import 'package:sakna_crm/features/today/presentation/today_work_screen.dart';

import 'support/load_fonts.dart';
import 'support/screenshot_frame.dart';

/// Exports one 390x844 PNG per approved screen.
///
/// Run with: flutter test --update-goldens test/screenshots_test.dart
void main() {
  final MockSessionRepository sessionRepository = MockSessionRepository();
  final SessionController session = SessionController(
    getSession: GetSession(sessionRepository),
    setRole: SetRole(sessionRepository),
    signIn: SignIn(sessionRepository),
    initialRole: AppRole.companyOwner,
  );

  setUpAll(loadAppFonts);

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    bool darkStatusBar = false,
    AppPalette palette = AppPalette.burgundy,
    AppDependencies? dependencies,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      AppScope(
        session: session,
        dependencies: dependencies ?? const AppDependencies(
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
          theme: AppTheme.build(palette),
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              padding: EdgeInsets.only(top: 47, bottom: 34),
              devicePixelRatio: 1,
              textScaler: TextScaler.noScaling,
            ),
            child: ScreenshotFrame(darkStatusBar: darkStatusBar, child: screen),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('01 login', (WidgetTester tester) async {
    await pumpScreen(tester, const LoginScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/01-login.png'),
    );
  });

  testWidgets('02 home', (WidgetTester tester) async {
    await pumpScreen(tester, const HomeScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/02-home.png'),
    );
  });

  testWidgets('03 leads', (WidgetTester tester) async {
    await pumpScreen(tester, const LeadsScreen(), darkStatusBar: false);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/03-leads.png'),
    );
  });

  testWidgets('04 lead profile', (WidgetTester tester) async {
    await pumpScreen(
      tester,
      const LeadDetailScreen(lead: MockLeadsData.mariamLead),
      darkStatusBar: false,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/04-lead-profile.png'),
    );
  });

  testWidgets('06 conversations', (WidgetTester tester) async {
    await pumpScreen(tester, const ConversationsScreen(), darkStatusBar: false);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/06-conversations.png'),
    );
  });

  testWidgets('07 chat', (WidgetTester tester) async {
    await pumpScreen(
      tester,
      const ChatScreen(conversation: MockConversationData.mariamConversation),
      darkStatusBar: false,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/07-chat.png'),
    );
  });

  testWidgets('08 change stage sheet', (WidgetTester tester) async {
    await pumpScreen(
      tester,
      const ChatScreen(conversation: MockConversationData.mariamConversation),
      darkStatusBar: false,
    );
    await tester.tap(find.textContaining('المرحلة:'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/08-change-stage.png'),
    );
  });

  testWidgets('09 assign sheet', (WidgetTester tester) async {
    await pumpScreen(
      tester,
      const ChatScreen(conversation: MockConversationData.mariamConversation),
      darkStatusBar: false,
    );
    await tester.tap(find.text('تعيين'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/09-assign.png'),
    );
  });

  testWidgets('10 pipeline', (WidgetTester tester) async {
    await pumpScreen(tester, const PipelineScreen(), darkStatusBar: false);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/10-pipeline.png'),
    );
  });

  testWidgets('11 lead card sheet', (WidgetTester tester) async {
    await pumpScreen(tester, const PipelineScreen(), darkStatusBar: false);
    await tester.tap(find.text('أحمد سامي').first);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/11-lead-card.png'),
    );
  });

  testWidgets('12 loss reason sheet', (WidgetTester tester) async {
    await pumpScreen(tester, const PipelineScreen(), darkStatusBar: false);
    await tester.tap(find.text('أحمد سامي').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تعليم خسارة'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/12-loss-reason.png'),
    );
  });

  testWidgets('05 call result sheet', (WidgetTester tester) async {
    await pumpScreen(
      tester,
      const LeadDetailScreen(lead: MockLeadsData.mariamLead),
      darkStatusBar: false,
    );
    await tester.tap(find.text('سجل مكالمة'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/05-call-result.png'),
    );
  });

  const SetupOptions setupOptions = SetupOptions(
    realEstateStages: MockOnboardingData.realEstateStages,
    timezones: MockOnboardingData.timezones,
    teamSizes: MockOnboardingData.teamSizes,
    lateReplyTargets: MockOnboardingData.lateReplyTargets,
  );

  Future<void> pumpSetup(
    WidgetTester tester,
    Widget screen, {
    bool darkStatusBar = true,
  }) async {
    await pumpScreen(tester, screen, darkStatusBar: darkStatusBar);
  }

  testWidgets('13 register', (WidgetTester tester) async {
    await pumpSetup(tester, const RegisterScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/13-register.png'),
    );
  });

  testWidgets('14 company', (WidgetTester tester) async {
    await pumpSetup(
      tester,
      const CompanyScreen(draft: OnboardingDraft(), options: setupOptions),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/14-company.png'),
    );
  });

  testWidgets('15 industry', (WidgetTester tester) async {
    await pumpSetup(
      tester,
      const IndustryScreen(draft: OnboardingDraft(), options: setupOptions),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/15-industry.png'),
    );
  });

  testWidgets('16 whatsapp', (WidgetTester tester) async {
    await pumpSetup(
      tester,
      const WhatsappScreen(draft: OnboardingDraft(), options: setupOptions),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/16-whatsapp.png'),
    );
  });

  testWidgets('17 team', (WidgetTester tester) async {
    await pumpSetup(
      tester,
      const TeamScreen(draft: OnboardingDraft(), options: setupOptions),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/17-team.png'),
    );
  });

  testWidgets('18 goals', (WidgetTester tester) async {
    await pumpSetup(
      tester,
      const GoalsScreen(draft: OnboardingDraft(), options: setupOptions),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/18-goals.png'),
    );
  });

  testWidgets('19 assignment', (WidgetTester tester) async {
    await pumpSetup(
      tester,
      const AssignmentScreen(draft: OnboardingDraft(), options: setupOptions),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/19-assignment.png'),
    );
  });

  testWidgets('21 employee profile', (WidgetTester tester) async {
    await pumpScreen(tester, const EmployeeProfileScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/21-employee-profile.png'),
    );
  });

  testWidgets('22 today work', (WidgetTester tester) async {
    await pumpScreen(tester, const TodayWorkScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/22-today-work.png'),
    );
  });

  testWidgets('20 ready', (WidgetTester tester) async {
    await pumpSetup(
      tester,
      const ReadyScreen(draft: OnboardingDraft(), options: setupOptions),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/20-ready.png'),
    );
  });

  testWidgets('23 not allowed', (WidgetTester tester) async {
    final SessionController sales = SessionController(
      getSession: GetSession(MockSessionRepository()),
      setRole: SetRole(MockSessionRepository()),
      signIn: SignIn(MockSessionRepository()),
      initialRole: AppRole.sales,
    );
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      AppScope(
        session: sales,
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
          home: ScreenshotFrame(
            darkStatusBar: true,
            child: NotAllowedScreen(
              session: sales,
              screen: AppScreen.home,
              onBack: () {},
              onGoToday: () {},
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/23-not-allowed.png'),
    );
  });

  testWidgets('settings company on the sky palette with a logo and branches', (
    WidgetTester tester,
  ) async {
    final Uint8List logo = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAIAAACQkWg2AAAAFklEQVR42mMQT+knCTGMahjVMHw1AADy2goQyMFvJAAAAABJRU5ErkJggg==',
    );
    await pumpScreen(
      tester,
      const SettingsCompanyScreen(),
      palette: AppPalette.sky,
      dependencies: AppDependencies(
        getHomeOverview: const GetHomeOverview(MockHomeRepository()),
        getLeads: const GetLeads(MockLeadsRepository()),
        getLeadProfile: const GetLeadProfile(MockLeadsRepository()),
        getConversations: const GetConversations(MockConversationRepository()),
        getConversationThread: const GetConversationThread(
          MockConversationRepository(),
        ),
        getPipeline: const GetPipeline(MockLeadsRepository()),
        getSetupOptions: const GetSetupOptions(MockOnboardingRepository()),
        completeOnboarding: const CompleteOnboarding(MockOnboardingRepository()),
        getEmployeeProfile: const GetEmployeeProfile(MockStaffRepository()),
        getTodayWork: const GetTodayWork(MockTodayRepository()),
        getAgenda: const GetAgenda(MockAgendaRepository()),
        createAppointment: const CreateAppointment(MockAgendaRepository()),
        recordAppointmentResult: RecordAppointmentResult(MockAgendaRepository()),
        getProjects: const GetProjects(MockProjectsRepository()),
        getUnits: const GetUnits(MockProjectsRepository()),
        getUnitMatches: const GetUnitMatches(MockProjectsRepository()),
        sendUnitMatch: const SendUnitMatch(MockProjectsRepository()),
        loadLogo: () async => logo,
        loadBranches: () async => <(String, String)>[
          ('01', 'الفرع الرئيسي — القاهرة'),
          ('02', 'فرع سوهاج'),
        ],
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/company-sky.png'),
    );
  });
}
