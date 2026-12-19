import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/api/api_client.dart';
import 'package:sakna_crm/features/onboarding/data/api_billing_repository.dart';
import 'package:sakna_crm/features/onboarding/domain/plan_option.dart';
import 'package:sakna_crm/core/di/app_scope.dart';
import 'package:sakna_crm/core/storage/token_store.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';
import 'package:sakna_crm/core/theme/app_theme_controller.dart';
import 'package:sakna_crm/core/theme/app_theme_scope.dart';
import 'package:sakna_crm/features/account/presentation/account_screen.dart';
import 'package:sakna_crm/features/agenda/data/mock_agenda_repository.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/create_appointment.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/get_agenda.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/record_appointment_result.dart';
import 'package:sakna_crm/features/auth/data/api_session_repository.dart';
import 'package:sakna_crm/features/auth/domain/usecases/get_session.dart';
import 'package:sakna_crm/features/auth/domain/usecases/set_role.dart';
import 'package:sakna_crm/features/auth/domain/usecases/sign_in.dart';
import 'package:sakna_crm/features/auth/domain/usecases/sign_out.dart';
import 'package:sakna_crm/features/auth/presentation/login_screen.dart';
import 'package:sakna_crm/features/auth/presentation/session_controller.dart';
import 'package:sakna_crm/features/conversations/data/mock_conversation_repository.dart';
import 'package:sakna_crm/features/conversations/domain/usecases/get_conversation_thread.dart';
import 'package:sakna_crm/features/conversations/domain/usecases/get_conversations.dart';
import 'support/mock_home_repository.dart';
import 'package:sakna_crm/features/home/domain/usecases/get_home_overview.dart';
import 'package:sakna_crm/features/leads/data/api_leads_repository.dart';
import 'package:sakna_crm/features/leads/domain/lead.dart';
import 'package:sakna_crm/features/leads/domain/lead_profile.dart';
import 'package:sakna_crm/features/leads/domain/leads_repository.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_lead_profile.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_leads.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_pipeline.dart';
import 'package:sakna_crm/features/leads/presentation/leads_screen.dart';
import 'package:sakna_crm/features/onboarding/data/mock_onboarding_repository.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/get_setup_options.dart';
import 'package:sakna_crm/features/projects/data/mock_projects_repository.dart';
import 'package:sakna_crm/features/projects/domain/usecases/get_projects.dart';
import 'package:sakna_crm/features/projects/domain/usecases/get_unit_matches.dart';
import 'package:sakna_crm/features/projects/domain/usecases/get_units.dart';
import 'package:sakna_crm/features/projects/domain/usecases/send_unit_match.dart';
import 'package:sakna_crm/features/staff/data/mock_staff_repository.dart';
import 'package:sakna_crm/features/staff/domain/usecases/get_employee_profile.dart';
import 'package:sakna_crm/features/today/data/mock_today_repository.dart';
import 'package:sakna_crm/features/today/domain/usecases/get_today_work.dart';
import 'package:sakna_crm/features/today/domain/usecases/set_task_done.dart';

import 'support/load_fonts.dart';
import 'support/screenshot_frame.dart';

/// Screenshots of the three screens of the first slice, rendered with data the
/// server returned. Run with the API up:
///   flutter test test/api_screens_test.dart --update-goldens
const String baseUrl = String.fromEnvironment(
  'SAKNA_API_URL',
  defaultValue: 'http://127.0.0.1:3000/api/v1',
);

/// Leads already fetched from the API, handed to the screen so the golden is
/// deterministic.
class PrefetchedLeads implements LeadsRepository {
  PrefetchedLeads(this.rows);

  final List<Lead> rows;

  @override
  Future<List<Lead>> fetchLeads({
    String? stage,
    String? owner,
    String? source,
    String? query,
  }) async =>
      rows;

  @override
  Future<List<Lead>> fetchPipelineLeads() async => rows;

  @override
  Future<LeadProfile> fetchProfile(String leadId) async =>
      throw UnimplementedError();
}

void main() {
  test('the plan catalogue comes from the server', () async {
    HttpOverrides.global = null;
    final List<PlanOption> plans =
        await ApiBillingRepository(ApiClient(baseUrl: baseUrl)).fetchPlans();
    expect(plans.length, greaterThanOrEqualTo(3));
    expect(plans.map((PlanOption plan) => plan.code), contains('trial'));
    expect(plans.map((PlanOption plan) => plan.code), contains('growth'));
    final PlanOption growth =
        plans.firstWhere((PlanOption plan) => plan.code == 'growth');
    expect(growth.monthlyPrice, greaterThan(0));
    expect(growth.currency, isNotEmpty);
  });

  late List<Lead> rows;
  late SessionController session;
  late SessionController ownerSession;

  setUpAll(() async {
    HttpOverrides.global = null;
    loadAppFonts();

    final ApiClient client = ApiClient(baseUrl: baseUrl);
    final ApiSessionRepository sales = ApiSessionRepository(
      client: client,
      tokenStore: InMemoryTokenStore(),
    );
    session = SessionController(
      getSession: GetSession(sales),
      setRole: SetRole(sales),
      signIn: SignIn(sales),
      signOutAction: SignOut(sales),
    );
    await session.load();
    expect(await session.signInWith('sales@sakna.dev', 'Sakna1234!'), isNull);

    rows = await ApiLeadsRepository(client).fetchLeads();
    expect(rows, isNotEmpty);

    final ApiClient ownerClient = ApiClient(baseUrl: baseUrl);
    final ApiSessionRepository owner = ApiSessionRepository(
      client: ownerClient,
      tokenStore: InMemoryTokenStore(),
    );
    ownerSession = SessionController(
      getSession: GetSession(owner),
      setRole: SetRole(owner),
      signIn: SignIn(owner),
      signOutAction: SignOut(owner),
    );
    await ownerSession.load();
    expect(await ownerSession.signInWith('owner@sakna.dev', 'Sakna1234!'), isNull);
  });

  testWidgets('01 login screen', (WidgetTester tester) async {
    await pumpScreen(tester, session, const LoginScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/api/01-login.png'),
    );
  });

  testWidgets('02 leads list from the database', (WidgetTester tester) async {
    await pumpScreen(
      tester,
      session,
      const LeadsScreen(),
      leads: PrefetchedLeads(rows),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/api/02-leads-db.png'),
    );
  });

  testWidgets('03 account screen without the role switch', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, ownerSession, const AccountScreen());
    expect(find.text('تجريبي: تغيير الدور'), findsNothing);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/api/03-account.png'),
    );
  });
}

Future<void> pumpScreen(
  WidgetTester tester,
  SessionController session,
  Widget screen, {
  LeadsRepository? leads,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final LeadsRepository leadsRepository =
      leads ?? PrefetchedLeads(const <Lead>[]);

  await tester.pumpWidget(
    AppThemeScope(
      controller: AppThemeController(),
      child: AppScope(
        session: session,
        dependencies: AppDependencies(
          getHomeOverview: const GetHomeOverview(MockHomeRepository()),
          getLeads: GetLeads(leadsRepository),
          getLeadProfile: GetLeadProfile(leadsRepository),
          getConversations: const GetConversations(MockConversationRepository()),
          getConversationThread:
              const GetConversationThread(MockConversationRepository()),
          getPipeline: GetPipeline(leadsRepository),
          getSetupOptions: const GetSetupOptions(MockOnboardingRepository()),
          completeOnboarding:
              const CompleteOnboarding(MockOnboardingRepository()),
          getEmployeeProfile: const GetEmployeeProfile(MockStaffRepository()),
          getTodayWork: const GetTodayWork(MockTodayRepository()),
          setTaskDone: SetTaskDone(MockTodayRepository()),
          getAgenda: const GetAgenda(MockAgendaRepository()),
          createAppointment: const CreateAppointment(MockAgendaRepository()),
          recordAppointmentResult: RecordAppointmentResult(MockAgendaRepository()),
          getProjects: const GetProjects(MockProjectsRepository()),
          getUnits: const GetUnits(MockProjectsRepository()),
          getUnitMatches: const GetUnitMatches(MockProjectsRepository()),
          sendUnitMatch: const SendUnitMatch(MockProjectsRepository()),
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
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              padding: EdgeInsets.only(top: 47, bottom: 34),
              devicePixelRatio: 1,
              textScaler: TextScaler.noScaling,
            ),
            child: ScreenshotFrame(child: screen),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}
