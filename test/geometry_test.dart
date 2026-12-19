import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/di/app_scope.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';
import 'package:sakna_crm/core/widgets/app_bottom_nav_bar.dart';
import 'package:sakna_crm/core/widgets/app_filter_chip.dart';
import 'package:sakna_crm/core/widgets/app_text_field.dart';
import 'package:sakna_crm/core/widgets/app_top_bar.dart';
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
import 'package:sakna_crm/features/auth/presentation/session_controller.dart';
import 'package:sakna_crm/features/conversations/data/mock_conversation_repository.dart';
import 'package:sakna_crm/features/conversations/domain/usecases/get_conversation_thread.dart';
import 'package:sakna_crm/features/conversations/domain/usecases/get_conversations.dart';
import 'support/mock_home_repository.dart';
import 'package:sakna_crm/features/home/domain/usecases/get_home_overview.dart';
import 'package:sakna_crm/features/home/presentation/home_screen.dart';
import 'package:sakna_crm/features/home/presentation/widgets/activity_list_card.dart';
import 'package:sakna_crm/features/home/presentation/widgets/home_hero.dart';
import 'package:sakna_crm/features/home/presentation/widgets/home_stats_row.dart';
import 'package:sakna_crm/features/home/presentation/widgets/monthly_goal_card.dart';
import 'package:sakna_crm/features/leads/data/mock_leads_data.dart';
import 'package:sakna_crm/features/leads/data/mock_leads_repository.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_lead_profile.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_leads.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_pipeline.dart';
import 'package:sakna_crm/features/leads/presentation/lead_detail_screen.dart';
import 'package:sakna_crm/features/leads/presentation/leads_screen.dart';
import 'package:sakna_crm/features/leads/presentation/widgets/contact_log_card.dart';
import 'package:sakna_crm/features/leads/presentation/widgets/lead_actions_row.dart';
import 'package:sakna_crm/features/leads/presentation/widgets/lead_card.dart';
import 'package:sakna_crm/features/leads/presentation/widgets/lead_interest_card.dart';
import 'package:sakna_crm/features/leads/presentation/widgets/lead_profile_hero.dart';
import 'package:sakna_crm/features/leads/presentation/widgets/leads_hero.dart';
import 'package:sakna_crm/features/leads/presentation/widgets/leads_search_field.dart';
import 'package:sakna_crm/features/leads/presentation/widgets/matching_units_card.dart';
import 'package:sakna_crm/features/onboarding/data/mock_onboarding_repository.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/get_setup_options.dart';
import 'package:sakna_crm/features/staff/data/mock_staff_repository.dart';
import 'package:sakna_crm/features/staff/domain/usecases/get_employee_profile.dart';
import 'package:sakna_crm/features/today/data/mock_today_repository.dart';
import 'package:sakna_crm/features/today/domain/usecases/get_today_work.dart';
import 'package:sakna_crm/features/today/domain/usecases/set_task_done.dart';

import 'support/load_fonts.dart';

/// Prints widget geometry so the layout can be compared to the design pixels.
void main() {
  final MockSessionRepository sessionRepository = MockSessionRepository();
  final SessionController session = SessionController(
    getSession: GetSession(sessionRepository),
    setRole: SetRole(sessionRepository),
    signIn: SignIn(sessionRepository),
    initialRole: AppRole.companyOwner,
  );

  setUpAll(loadAppFonts);

  Future<void> pump(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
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
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              padding: EdgeInsets.only(top: 47, bottom: 34),
              devicePixelRatio: 1,
              textScaler: TextScaler.noScaling,
            ),
            child: screen,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void dump(WidgetTester tester, String label, Finder finder) {
    if (finder.evaluate().isEmpty) {
      // ignore: avoid_print
      print('$label: MISSING');
      return;
    }
    final Rect rect = tester.getRect(finder.first);
    // ignore: avoid_print
    print(
      '$label: ${rect.top.toStringAsFixed(1)}..${rect.bottom.toStringAsFixed(1)} '
      '(${rect.height.toStringAsFixed(1)}) x ${rect.left.toStringAsFixed(1)}..${rect.right.toStringAsFixed(1)}',
    );
  }

  testWidgets('login geometry', (WidgetTester tester) async {
    await pump(tester, const LoginScreen());
    dump(tester, 'hero', find.byType(Stack).first);
    dump(tester, 'title', find.text('تسجيل الدخول'));
    dump(tester, 'subtitle', find.text('ادخل بحساب الشغل علشان تبدأ يومك.'));
    dump(tester, 'labelEmail', find.text('البريد الإلكتروني'));
    dump(tester, 'fieldEmail', find.byType(AppTextField).first);
    dump(tester, 'labelPass', find.text('كلمة المرور'));
    dump(tester, 'fieldPass', find.byType(AppTextField).last);
    dump(tester, 'loginBtn', find.text('دخول'));
    dump(tester, 'forgot', find.text('نسيت كلمة المرور؟'));
    dump(tester, 'register', find.text('سجّل شركتك'));
    dump(tester, 'notice', find.text('نموذج تجريبي، ما تدخلش بيانات حقيقية.'));
  });

  testWidgets('home geometry', (WidgetTester tester) async {
    await pump(tester, const HomeScreen());
    dump(tester, 'hero', find.byType(HomeHero));
    dump(tester, 'stats', find.byType(HomeStatsRow));
    dump(tester, 'goal', find.byType(MonthlyGoalCard));
    dump(tester, 'activityTitle', find.text('آخر نشاط'));
    dump(tester, 'activity', find.byType(ActivityListCard));
    dump(tester, 'nav', find.byType(AppBottomNavBar));
  });

  testWidgets('leads geometry', (WidgetTester tester) async {
    await pump(tester, const LeadsScreen());
    dump(tester, 'header', find.byType(AppTopBar));
    dump(tester, 'hero', find.byType(LeadsHero));
    dump(tester, 'search', find.byType(LeadsSearchField));
    dump(tester, 'chip', find.byType(AppFilterChip).first);
    dump(tester, 'results', find.textContaining('نتائج'));
    dump(tester, 'allLeads', find.text('كل العملاء'));
    dump(tester, 'card1', find.byType(LeadCard).at(0));
    dump(tester, 'card2', find.byType(LeadCard).at(1));
    dump(tester, 'card4', find.byType(LeadCard).at(3));
    dump(tester, 'nav', find.byType(AppBottomNavBar));
  });

  testWidgets('lead detail geometry', (WidgetTester tester) async {
    await pump(tester, const LeadDetailScreen(lead: MockLeadsData.mariamLead));
    dump(tester, 'header', find.byType(AppTopBar));
    dump(tester, 'hero', find.byType(LeadProfileHero));
    dump(tester, 'actions', find.byType(LeadActionsRow));
    dump(tester, 'interest', find.byType(LeadInterestCard));
    dump(tester, 'matching', find.byType(MatchingUnitsCard));
    dump(tester, 'log', find.byType(ContactLogCard));
    dump(tester, 'nav', find.byType(AppBottomNavBar));
  });

  testWidgets('sheet geometry', (WidgetTester tester) async {
    await pump(tester, const LeadDetailScreen(lead: MockLeadsData.mariamLead));
    await tester.tap(find.text('سجل مكالمة'));
    await tester.pumpAndSettle();
    dump(tester, 'title', find.text('نتيجة المكالمة'));
    dump(
      tester,
      'hint',
      find.text('سجل اللي حصل وحدد خطوة المتابعة أو ملاحظة'),
    );
    dump(tester, 'q1', find.text('١. إيه نتيجة المكالمة؟'));
    dump(tester, 'chips1', find.text('ردّت'));
    dump(tester, 'q2', find.text('٢. حدد متابعة'));
    dump(tester, 'note', find.text('ملاحظة قصيرة (اختياري)'));
    dump(tester, 'save', find.text('حفظ النتيجة'));
  });
}
