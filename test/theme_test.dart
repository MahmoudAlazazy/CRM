import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/di/app_scope.dart';
import 'package:sakna_crm/core/theme/app_colors.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';
import 'package:sakna_crm/core/theme/app_theme_controller.dart';
import 'package:sakna_crm/core/theme/app_theme_scope.dart';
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
import 'package:sakna_crm/features/auth/presentation/session_controller.dart';
import 'package:sakna_crm/features/conversations/data/mock_conversation_repository.dart';
import 'package:sakna_crm/features/conversations/domain/usecases/get_conversation_thread.dart';
import 'package:sakna_crm/features/conversations/domain/usecases/get_conversations.dart';
import 'support/mock_home_repository.dart';
import 'package:sakna_crm/features/home/domain/usecases/get_home_overview.dart';
import 'package:sakna_crm/features/leads/data/mock_leads_repository.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_lead_profile.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_leads.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_pipeline.dart';
import 'package:sakna_crm/features/onboarding/data/mock_onboarding_repository.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/get_setup_options.dart';
import 'package:sakna_crm/features/staff/data/mock_staff_repository.dart';
import 'package:sakna_crm/features/staff/domain/usecases/get_employee_profile.dart';
import 'package:sakna_crm/features/today/data/mock_today_repository.dart';
import 'package:sakna_crm/features/today/domain/usecases/get_today_work.dart';
import 'package:sakna_crm/features/today/domain/usecases/set_task_done.dart';
import 'package:sakna_crm/features/today/presentation/today_work_screen.dart';

import 'support/load_fonts.dart';
import 'support/screenshot_frame.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpWithTheme(
    WidgetTester tester,
    AppThemeId id,
    Widget screen,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final AppThemeController theme = AppThemeController(initial: id);
    final MockSessionRepository repo = MockSessionRepository();
    final SessionController session = SessionController(
      getSession: GetSession(repo),
      setRole: SetRole(repo),
      signIn: SignIn(repo),
      initialRole: AppRole.sales,
    );

    await tester.pumpWidget(
      AppThemeScope(
        controller: theme,
        child: AppScope(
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
            theme: AppTheme.build(AppPalette.byId(id)),
            locale: const Locale('ar'),
            supportedLocales: const <Locale>[Locale('ar')],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: ScreenshotFrame(darkStatusBar: true, child: screen),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('default look is the light sky', () {
    final AppThemeController controller = AppThemeController();
    expect(controller.current, AppThemeId.sky);
    expect(controller.palette.label, 'أزرق سماوي');
    expect(controller.palette.background.computeLuminance(), greaterThan(0.8));
  });

  test('applying a palette changes the tokens', () {
    AppColors.apply(AppPalette.burgundy);
    final Color before = AppColors.primary;
    AppColors.apply(AppPalette.sky);
    expect(AppColors.primary, isNot(before));
    expect(AppColors.primary, AppPalette.sky.primary);
    AppColors.apply(AppPalette.burgundy);
  });

  testWidgets('switching the theme repaints the today screen', (
    WidgetTester tester,
  ) async {
    await pumpWithTheme(tester, AppThemeId.burgundy, const TodayWorkScreen());
    final Container header = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(TodayWorkScreen),
            matching: find.byType(Container),
          )
          .first,
    );
    expect(
      (header.decoration as BoxDecoration?)?.color ?? AppColors.primary,
      AppPalette.burgundy.primary,
    );
  });

  testWidgets('golden burgundy', (WidgetTester tester) async {
    await pumpWithTheme(tester, AppThemeId.burgundy, const TodayWorkScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/30-theme-burgundy.png'),
    );
  });

  testWidgets('golden graphite', (WidgetTester tester) async {
    await pumpWithTheme(tester, AppThemeId.graphite, const TodayWorkScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/31-theme-graphite.png'),
    );
  });

  testWidgets('golden green', (WidgetTester tester) async {
    await pumpWithTheme(tester, AppThemeId.green, const TodayWorkScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/33-theme-green.png'),
    );
  });

  testWidgets('golden sky', (WidgetTester tester) async {
    await pumpWithTheme(tester, AppThemeId.sky, const TodayWorkScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/32-theme-sky.png'),
    );
  });
}
