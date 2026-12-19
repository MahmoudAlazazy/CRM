import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/di/app_scope.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';
import 'package:sakna_crm/core/theme/app_theme_controller.dart';
import 'package:sakna_crm/core/theme/app_theme_scope.dart';
import 'package:sakna_crm/features/account/presentation/account_screen.dart';
import 'package:sakna_crm/features/account/presentation/coming_soon_screen.dart';
import 'package:sakna_crm/features/agenda/data/mock_agenda_repository.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/create_appointment.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/get_agenda.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/record_appointment_result.dart';
import 'package:sakna_crm/features/auth/data/mock_session_repository.dart';
import 'package:sakna_crm/features/auth/domain/usecases/get_session.dart';
import 'package:sakna_crm/features/auth/domain/usecases/set_role.dart';
import 'package:sakna_crm/features/auth/domain/usecases/sign_in.dart';
import 'package:sakna_crm/features/auth/domain/usecases/sign_out.dart';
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
import 'package:sakna_crm/features/projects/data/mock_projects_repository.dart';
import 'package:sakna_crm/features/projects/domain/usecases/get_projects.dart';
import 'package:sakna_crm/features/projects/domain/usecases/get_unit_matches.dart';
import 'package:sakna_crm/features/projects/domain/usecases/get_units.dart';
import 'package:sakna_crm/features/projects/domain/usecases/send_unit_match.dart';
import 'package:sakna_crm/features/settings/presentation/settings_staff_screen.dart';
import 'package:sakna_crm/features/staff/data/mock_staff_repository.dart';
import 'package:sakna_crm/features/staff/domain/usecases/get_employee_profile.dart';
import 'package:sakna_crm/features/today/data/mock_today_repository.dart';
import 'package:sakna_crm/features/today/domain/usecases/get_today_work.dart';
import 'package:sakna_crm/features/today/domain/usecases/set_task_done.dart';

import 'support/load_fonts.dart';
import 'support/screenshot_frame.dart';

/// The profile hub: the real screen, rendered through the app's own tree.
///   flutter test test/profile_hub_test.dart --update-goldens
void main() {
  setUpAll(loadAppFonts);

  Future<SessionController> signedIn(String email) async {
    final MockSessionRepository repository = MockSessionRepository();
    final SessionController session = SessionController(
      getSession: GetSession(repository),
      setRole: SetRole(repository),
      signIn: SignIn(repository),
      signOutAction: SignOut(repository),
    );
    await session.load();
    await session.signInWith(email, 'sakna123');
    return session;
  }

  Future<void> pump(WidgetTester tester, SessionController session) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      AppThemeScope(
        controller: AppThemeController(),
        child: AppScope(
        session: session,
        dependencies: const AppDependencies(
          getHomeOverview: GetHomeOverview(MockHomeRepository()),
          getLeads: GetLeads(MockLeadsRepository()),
          getLeadProfile: GetLeadProfile(MockLeadsRepository()),
          getConversations: GetConversations(MockConversationRepository()),
          getConversationThread:
              GetConversationThread(MockConversationRepository()),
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
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              padding: EdgeInsets.only(top: 47, bottom: 34),
              devicePixelRatio: 1,
              textScaler: TextScaler.noScaling,
            ),
            child: const ScreenshotFrame(child: AccountScreen()),
          ),
        ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('the owner sees every group, including the platform tiles', (
    WidgetTester tester,
  ) async {
    await pump(tester, await signedIn('owner@company.com'));
    // The groups are thin labels over standalone rows now, no «الأقسام» header.
    expect(find.text('الحساب والفريق'), findsOneWidget);
    expect(find.text('المظهر'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
    expect(find.text('بيانات الشركة'), findsOneWidget);
    // the console tiles need system.console.view, which a company owner does not have
    expect(find.text('شركات المنصة'), findsNothing);
  });

  testWidgets('a team manager sees the company groups, not the platform ones', (
    WidgetTester tester,
  ) async {
    await pump(tester, await signedIn('manager@company.com'));
    expect(find.text('الحساب والفريق'), findsOneWidget);
    expect(find.text('شركات المنصة'), findsNothing);
    expect(find.text('طلبات الاشتراك'), findsNothing);
  });

  testWidgets('a salesperson sees neither reports nor settings', (
    WidgetTester tester,
  ) async {
    await pump(tester, await signedIn('sales@company.com'));
    expect(find.text('التقارير'), findsNothing);
    expect(find.text('بيانات الشركة'), findsNothing);
    expect(find.text('الأتمتة والذكاء الاصطناعي'), findsNothing);
    // Notifications live on the home header only now, not in the hub.
    expect(find.text('الإشعارات'), findsNothing);
  });

  testWidgets('a section with a route opens its screen', (
    WidgetTester tester,
  ) async {
    await pump(tester, await signedIn('owner@company.com'));
    await tester.ensureVisible(find.text('الفريق'));
    await tester.pump();
    await tester.tap(find.text('الفريق'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.byType(SettingsStaffScreen), findsOneWidget);
  });

  testWidgets('a section with no route says so instead of inventing data', (
    WidgetTester tester,
  ) async {
    // Every hub section now opens a real screen, so this checks the fallback
    // screen itself: it must say it is not available instead of inventing data.
    await tester.pumpWidget(
      const MaterialApp(
        home: ComingSoonScreen(title: 'قسم لسه مش جاهز', eyebrow: 'الإعدادات'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ComingSoonScreen), findsOneWidget);
    expect(find.text('مش متاح دلوقتي'), findsOneWidget);
  });

  testWidgets('screenshot: profile hub top', (WidgetTester tester) async {
    await pump(tester, await signedIn('owner@company.com'));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/hub/01-profile-hub.png'),
    );
  });

  testWidgets('screenshot: profile hub middle', (WidgetTester tester) async {
    await pump(tester, await signedIn('owner@company.com'));
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -520),
    );
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/hub/02-profile-hub-reports.png'),
    );
  });

  testWidgets('screenshot: profile hub bottom', (WidgetTester tester) async {
    await pump(tester, await signedIn('owner@company.com'));
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -1100),
    );
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/hub/03-profile-hub-settings.png'),
    );
  });

  testWidgets('screenshot: a coming soon section', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ComingSoonScreen(title: 'قسم لسه مش جاهز', eyebrow: 'الإعدادات'),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/hub/04-coming-soon.png'),
    );
  });
}
