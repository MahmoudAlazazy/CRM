import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/di/app_scope.dart';
import 'package:sakna_crm/core/api/api_client.dart';
import 'package:sakna_crm/features/onboarding/data/api_billing_repository.dart';
import 'package:sakna_crm/features/settings/domain/billing_overview.dart';
import 'package:sakna_crm/features/settings/domain/usecases/get_billing_overview.dart';
import 'package:sakna_crm/features/settings/domain/usecases/request_plan.dart';

import 'package:sakna_crm/core/strings/app_strings.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/widgets/app_card.dart';
import 'package:sakna_crm/core/widgets/app_side_drawer.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';
import 'package:sakna_crm/core/theme/app_theme_controller.dart';
import 'package:sakna_crm/core/theme/app_theme_scope.dart';
import 'package:sakna_crm/features/account/presentation/account_screen.dart';
import 'package:sakna_crm/features/agenda/data/mock_agenda_repository.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/create_appointment.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/get_agenda.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/record_appointment_result.dart';
import 'package:sakna_crm/features/settings/domain/audit_row.dart';
import 'package:sakna_crm/features/settings/domain/staff_row.dart';
import 'package:sakna_crm/features/agenda/presentation/add_appointment_screen.dart';
import 'package:sakna_crm/features/agenda/presentation/agenda_screen.dart';
import 'package:sakna_crm/features/auth/data/mock_session_repository.dart';
import 'package:sakna_crm/features/auth/presentation/not_allowed_screen.dart';
import 'package:sakna_crm/features/broadcast/presentation/broadcast_composer_screen.dart';
import 'package:sakna_crm/features/ai/presentation/ai_agent_screen.dart';
import 'package:sakna_crm/features/ai/presentation/ai_assistant_screen.dart';
import 'package:sakna_crm/features/ai/presentation/ai_knowledge_screen.dart';
import 'package:sakna_crm/features/ai/presentation/ai_usage_screen.dart';
import 'package:sakna_crm/features/automation/presentation/automation_screen.dart';
import 'package:sakna_crm/features/broadcast/presentation/broadcast_list_screen.dart';
import 'package:sakna_crm/features/console/presentation/console_companies_screen.dart';
import 'package:sakna_crm/features/home/presentation/home_screen.dart';
import 'package:sakna_crm/features/console/presentation/console_plans_screen.dart';
import 'package:sakna_crm/features/console/presentation/console_signups_screen.dart';
import 'package:sakna_crm/features/settings/presentation/settings_channels_screen.dart';
import 'package:sakna_crm/features/reports/presentation/report_conversations_screen.dart';
import 'package:sakna_crm/features/reports/presentation/report_funnel_screen.dart';
import 'package:sakna_crm/features/reports/presentation/report_response_screen.dart';
import 'package:sakna_crm/features/reports/presentation/report_team_screen.dart';
import 'package:sakna_crm/features/reports/presentation/report_leaderboard_screen.dart';
import 'package:sakna_crm/features/reports/presentation/report_distribution_screen.dart';
import 'package:sakna_crm/features/reports/presentation/report_loss_screen.dart';
import 'package:sakna_crm/features/reports/presentation/report_viewings_screen.dart';
import 'package:sakna_crm/features/reports/presentation/report_followups_screen.dart';
import 'package:sakna_crm/features/reports/presentation/report_broadcast_screen.dart';
import 'package:sakna_crm/features/reports/presentation/report_csat_screen.dart';
import 'package:sakna_crm/features/reports/presentation/report_sla_screen.dart';
import 'package:sakna_crm/features/reports/presentation/report_attendance_screen.dart';
import 'package:sakna_crm/features/conversations/presentation/customer_history_screen.dart';
import 'package:sakna_crm/features/reports/presentation/report_sources_screen.dart';
import 'package:sakna_crm/features/settings/presentation/settings_audit_screen.dart';
import 'package:sakna_crm/features/settings/presentation/settings_billing_screen.dart';
import 'package:sakna_crm/features/settings/presentation/settings_company_screen.dart';
import 'package:sakna_crm/features/settings/presentation/settings_fields_screen.dart';
import 'package:sakna_crm/features/settings/presentation/settings_notifications_screen.dart';
import 'package:sakna_crm/features/settings/presentation/settings_replies_screen.dart';
import 'package:sakna_crm/features/settings/presentation/settings_stages_screen.dart';
import 'package:sakna_crm/features/settings/presentation/settings_roles_screen.dart';
import 'package:sakna_crm/features/settings/presentation/settings_routing_screen.dart';
import 'package:sakna_crm/features/settings/presentation/settings_staff_screen.dart';
import 'package:sakna_crm/features/conversations/presentation/book_appointment_screen.dart';
import 'package:sakna_crm/features/conversations/presentation/customer_notes_screen.dart';
import 'package:sakna_crm/features/leads/presentation/excel_import_screen.dart';
import 'package:sakna_crm/features/notifications/presentation/notifications_screen.dart';
import 'package:sakna_crm/features/projects/domain/project.dart';
import 'package:sakna_crm/features/projects/presentation/projects_screen.dart';
import 'package:sakna_crm/features/projects/presentation/unit_match_screen.dart';
import 'package:sakna_crm/features/projects/presentation/units_screen.dart';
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
import 'package:sakna_crm/features/home/data/mock_home_repository.dart';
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
import 'package:sakna_crm/features/today/presentation/today_work_screen.dart';

import 'support/load_fonts.dart';
import 'support/screenshot_frame.dart';

Future<void> pumpRoleForMeasure(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: screen));
  await tester.pumpAndSettle();
}

/// The billing screen reads the server; the picture uses the seeded demo company.
class _FakeBillingOverview extends ApiBillingRepository {
  _FakeBillingOverview() : super(ApiClient(baseUrl: ''));

  @override
  Future<BillingOverview> fetchOverview() async => const BillingOverview(
        planName: 'النمو',
        planCode: 'growth',
        status: 'active',
        daysLeft: null,
        usage: <UsageRow>[
          UsageRow('المستخدمين', 24, 30),
          UsageRow('العملاء', 1240, 5000),
        ],
        planLimits: <String>['30 مستخدم', '5000 عميل'],
        plans: <BillingPlan>[
          BillingPlan(
            code: 'growth',
            name: 'النمو',
            tagline: 'فريق بيسخن والأتمتة شغالة',
            monthlyPrice: 5000,
            yearlyPrice: 50000,
            currency: 'EGP',
          ),
        ],
      );

  @override
  Future<void> requestPlan({
    required String planCode,
    required String billingCycle,
  }) async {}
}

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpRole(
    WidgetTester tester,
    AppRole role,
    Widget screen, {
    String email = 'manager@company.com',
    bool switchRoleAfterSignIn = false,
  }) async {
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

    await session.signInWith(email, 'sakna123');
    if (switchRoleAfterSignIn) {
      await session.switchRole(role);
    }

    await tester.pumpWidget(
      AppScope(
        session: session,
        dependencies: AppDependencies(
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
          getBillingOverview: GetBillingOverview(_FakeBillingOverview()),
          requestPlan: RequestPlan(_FakeBillingOverview()),
          loadAudit: () async => const <AuditRow>[
            (actor: 'سارة علي', what: 'غيّرت قاعدة توزيع الواتساب', detail: 'من التناوب لفريق أ إلى التوزيع بالأوزان', when: 'النهارده 2:40 م'),
            (actor: 'محمود محمد', what: 'دعا موظف جديد', detail: 'كريم فؤاد — سيلز في فريق ب', when: 'النهارده 11:15 ص'),
            (actor: 'أحمد حسن', what: 'صدّر قائمة العملاء', detail: '412 عميل', when: 'امبارح 5:20 م'),
            (actor: 'محمود محمد', what: 'غيّر صلاحية', detail: 'مدير الفريق بقى يقدر يبعت رسائل جماعية', when: 'امبارح 10:05 ص'),
            (actor: 'سارة علي', what: 'عدّلت مرحلة', detail: 'اسم "معاينة" اتغير لـ"زيارة وحدة"', when: '12 نوفمبر 4:30 م'),
          ],
          loadStaff: () async => const <StaffRow>[
            (name: 'محمود محمد', role: 'صاحب الشركة', team: 'الإدارة', status: 'نشط', lastSeen: 'دلوقتي'),
            (name: 'سارة علي', role: 'مدير', team: 'الإدارة', status: 'نشط', lastSeen: 'من 5 دقايق'),
            (name: 'أحمد حسن', role: 'مدير فريق', team: 'فريق أ', status: 'نشط', lastSeen: 'من ساعة'),
            (name: 'منى إبراهيم', role: 'سيلز', team: 'فريق أ', status: 'نشط', lastSeen: 'من 20 دقيقة'),
            (name: 'كريم فؤاد', role: 'سيلز', team: 'فريق ب', status: 'دعوة مبعوتة', lastSeen: 'لسه مادخلش'),
            (name: 'هدى سمير', role: 'مساعد', team: 'فريق ب', status: 'موقوف', lastSeen: 'من 3 أيام'),
          ],
        ),
        child: AppThemeScope(
          controller: AppThemeController(initial: AppThemeId.burgundy),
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
              child: ScreenshotFrame(darkStatusBar: true, child: screen),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('24 account', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.teamManager, const AccountScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/24-account.png'),
    );
  });

  testWidgets('25 nav sales', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.sales,
      const TodayWorkScreen(),
      email: 'sales@company.com',
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/25-nav-sales.png'),
    );
  });

  testWidgets('26 nav assistant', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.assistant,
      const TodayWorkScreen(),
      email: 'assistant@company.com',
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/26-nav-assistant.png'),
    );
  });

  testWidgets('27 nav manager', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.teamManager,
      const TodayWorkScreen(),
      email: 'manager@company.com',
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/27-nav-manager.png'),
    );
  });
  testWidgets('28 agenda', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.sales, const AgendaScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/28-agenda.png'),
    );
  });

  testWidgets('29 add appointment', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.teamManager, const AddAppointmentScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/29-add-appointment.png'),
    );
  });
  testWidgets('34 projects', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.sales, const ProjectsScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/34-projects.png'),
    );
  });

  testWidgets('35 units', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.sales,
      const UnitsScreen(project: _demoProject),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/35-units.png'),
    );
  });

  testWidgets('36 unit match', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.sales, const UnitMatchScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/36-unit-match.png'),
    );
  });
  testWidgets('37 excel import', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.teamManager, const ExcelImportScreen());
    await tester.tap(find.text('اختار الملف'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/37-excel-import.png'),
    );
  });
  testWidgets('38 notifications', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.sales, const NotificationsScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/38-notifications.png'),
    );
  });

  testWidgets('39 side drawer', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_drawerDemo());
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/39-side-drawer.png'),
    );
  });

  testWidgets('40 customer notes', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.sales,
      const CustomerNotesScreen(customerName: 'مريم عادل'),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/40-customer-notes.png'),
    );
  });

  testWidgets('41 book appointment', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.sales,
      const BookAppointmentScreen(customerName: 'مريم عادل'),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/41-book-appointment.png'),
    );
  });

  testWidgets('42 broadcast list', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.teamManager, const BroadcastListScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/42-broadcast-list.png'),
    );
  });

  testWidgets('43 broadcast composer', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.teamManager,
      const BroadcastComposerScreen(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/43-broadcast-composer.png'),
    );
  });

  testWidgets('44 ai agent', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.teamManager, const AiAgentScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/44-ai-agent.png'),
    );
  });

  testWidgets('45 ai knowledge', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.teamManager, const AiKnowledgeScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/45-ai-knowledge.png'),
    );
  });

  testWidgets('46 ai assistant', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.teamManager, const AiAssistantScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/46-ai-assistant.png'),
    );
  });

  testWidgets('47 ai usage', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.teamManager, const AiUsageScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/47-ai-usage.png'),
    );
  });

  testWidgets('48 automation', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.teamManager, const AutomationScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/48-automation.png'),
    );
  });

  testWidgets('49 console companies', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.systemOwner,
      const ConsoleCompaniesScreen(),
      switchRoleAfterSignIn: true,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/49-console-companies.png'),
    );
  });

  testWidgets('50 console plans', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.systemOwner,
      const ConsolePlansScreen(),
      switchRoleAfterSignIn: true,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/50-console-plans.png'),
    );
  });

  testWidgets('51 console signups', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.systemOwner,
      const ConsoleSignupsScreen(),
      switchRoleAfterSignIn: true,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/51-console-signups.png'),
    );
  });

  testWidgets('52 settings company', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.companyOwner,
      const SettingsCompanyScreen(),
      email: 'owner@company.com',
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/52-settings-company.png'),
    );
  });

  testWidgets('53 settings staff', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const SettingsStaffScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/53-settings-staff.png'),
    );
  });

  testWidgets('54 settings roles', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.companyOwner,
      const SettingsRolesScreen(),
      email: 'owner@company.com',
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/54-settings-roles.png'),
    );
  });

  testWidgets('55 settings channels', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.companyOwner,
      const SettingsChannelsScreen(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/55-settings-channels.png'),
    );
  });

  testWidgets('56 settings routing', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const SettingsRoutingScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/56-settings-routing.png'),
    );
  });

  testWidgets('57 settings stages', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const SettingsStagesScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/57-settings-stages.png'),
    );
  });

  testWidgets('58 settings fields', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const SettingsFieldsScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/58-settings-fields.png'),
    );
  });

  testWidgets('59 settings replies', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const SettingsRepliesScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/59-settings-replies.png'),
    );
  });

  testWidgets('60 settings notifications', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.companyOwner,
      const SettingsNotificationsScreen(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/60-settings-notifications.png'),
    );
  });

  testWidgets('61 settings audit', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const SettingsAuditScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/61-settings-audit.png'),
    );
  });

  testWidgets('62 settings billing', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.companyOwner,
      const SettingsBillingScreen(),
      email: 'owner@company.com',
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/62-settings-billing.png'),
    );
  });

  testWidgets('63 report funnel', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const ReportFunnelScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/63-report-funnel.png'),
    );
  });

  testWidgets('64 report sources', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const ReportSourcesScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/64-report-sources.png'),
    );
  });

  testWidgets('65 report conversations', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.companyOwner,
      const ReportConversationsScreen(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/65-report-conversations.png'),
    );
  });

  testWidgets('66 report response', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const ReportResponseScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/66-report-response.png'),
    );
  });

  testWidgets('67 report team', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const ReportTeamScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/67-report-team.png'),
    );
  });

  testWidgets('68 report leaderboard', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const ReportLeaderboardScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/68-report-leaderboard.png'),
    );
  });

  testWidgets('69 report distribution', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.companyOwner,
      const ReportDistributionScreen(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/69-report-distribution.png'),
    );
  });

  testWidgets('70 report loss', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const ReportLossScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/70-report-loss.png'),
    );
  });

  testWidgets('71 report viewings', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const ReportViewingsScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/71-report-viewings.png'),
    );
  });

  testWidgets('72 report follow ups', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const ReportFollowUpsScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/72-report-followups.png'),
    );
  });

  testWidgets('73 report broadcast', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const ReportBroadcastScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/73-report-broadcast.png'),
    );
  });

  testWidgets('74 report csat', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const ReportCsatScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/74-report-csat.png'),
    );
  });

  testWidgets('75 report sla', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const ReportSlaScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/75-report-sla.png'),
    );
  });

  testWidgets('76 report attendance', (WidgetTester tester) async {
    await pumpRole(tester, AppRole.companyOwner, const ReportAttendanceScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/76-report-attendance.png'),
    );
  });

  testWidgets('77 customer history', (WidgetTester tester) async {
    await pumpRole(
      tester,
      AppRole.companyOwner,
      const CustomerHistoryScreen(customerName: 'سارة عبد الله'),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/77-customer-history.png'),
    );
  });

  testWidgets('team manager is kept out of the plan and the roles grid', (
    WidgetTester tester,
  ) async {
    await pumpRole(tester, AppRole.teamManager, const SettingsBillingScreen());
    expect(find.byType(NotAllowedScreen), findsOneWidget);

    await pumpRole(tester, AppRole.teamManager, const SettingsRolesScreen());
    expect(find.byType(NotAllowedScreen), findsOneWidget);
  });

  testWidgets('settings hub hides the owner-only sections from a manager', (
    WidgetTester tester,
  ) async {
    await pumpRole(tester, AppRole.teamManager, const SettingsCompanyScreen());
    expect(find.text(AppStrings.settingsStaff), findsOneWidget);
    expect(find.text(AppStrings.settingsBilling), findsNothing);
    expect(find.text(AppStrings.settingsRoles), findsNothing);
  });

  testWidgets('every demo account opens its landing screen with data', (
    WidgetTester tester,
  ) async {
    await pumpRole(
      tester,
      AppRole.companyOwner,
      const HomeScreen(),
      email: 'owner@company.com',
    );
    expect(find.byType(NotAllowedScreen), findsNothing);
    expect(find.byType(AppCard), findsWidgets);

    await pumpRole(
      tester,
      AppRole.teamManager,
      const HomeScreen(),
      email: 'manager@company.com',
    );
    expect(find.byType(NotAllowedScreen), findsNothing);
    expect(find.byType(AppCard), findsWidgets);

    await pumpRole(
      tester,
      AppRole.sales,
      const TodayWorkScreen(),
      email: 'sales@company.com',
    );
    expect(find.byType(NotAllowedScreen), findsNothing);
    expect(find.byType(AppCard), findsWidgets);

    await pumpRole(
      tester,
      AppRole.assistant,
      const TodayWorkScreen(),
      email: 'assistant@company.com',
    );
    expect(find.byType(NotAllowedScreen), findsNothing);
    expect(find.byType(AppCard), findsWidgets);

    await pumpRole(
      tester,
      AppRole.systemOwner,
      const ConsoleCompaniesScreen(),
      email: 'system@instinct.com',
    );
    expect(find.byType(NotAllowedScreen), findsNothing);
    expect(find.textContaining('سكنا'), findsWidgets);
  });
}

const Project _demoProject = Project(
  id: 'skana-1',
  name: 'سكنا 1',
  developer: 'سكنا للتطوير العقاري',
  location: 'التجمع الخامس',
  minPrice: 2450000,
  totalUnits: 48,
  availableUnits: 12,
  reservedUnits: 6,
  soldUnits: 30,
);

Widget _drawerDemo() {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar')],
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: AppTheme.build(AppPalette.burgundy),
    home: Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: Row(
        children: <Widget>[
          SizedBox(
            width: 304,
            child: AppSideDrawer(
              userName: 'هالة سعيد',
              userRole: 'مدير فريق',
              groups: <DrawerGroup>[
                DrawerGroup(
                  title: AppStrings.drawerGroupDaily,
                  links: <DrawerLink>[
                    DrawerLink(
                      label: AppStrings.todayTitle,
                      icon: Icons.home_outlined,
                      badge: 4,
                    ),
                    DrawerLink(
                      label: AppStrings.conversationsTitle,
                      icon: Icons.chat_bubble_outline_rounded,
                      badge: 3,
                    ),
                    DrawerLink(
                      label: AppStrings.agendaTitle,
                      icon: Icons.event_outlined,
                    ),
                  ],
                ),
                DrawerGroup(
                  title: AppStrings.drawerGroupProperty,
                  links: <DrawerLink>[
                    DrawerLink(
                      label: AppStrings.projectsTitle,
                      icon: Icons.apartment_outlined,
                    ),
                    DrawerLink(
                      label: AppStrings.navLeads,
                      icon: Icons.people_outline_rounded,
                    ),
                  ],
                ),
                DrawerGroup(
                  title: AppStrings.drawerGroupGrowth,
                  links: <DrawerLink>[
                    DrawerLink(
                      label: 'الرسائل الجماعية',
                      icon: Icons.campaign_outlined,
                    ),
                    DrawerLink(label: 'الأوتوميشن', icon: Icons.bolt_outlined),
                    DrawerLink(
                      label: 'الذكاء الاصطناعي',
                      icon: Icons.auto_awesome_outlined,
                    ),
                  ],
                ),
                DrawerGroup(
                  title: AppStrings.drawerGroupSystem,
                  links: <DrawerLink>[
                    DrawerLink(
                      label: AppStrings.navReports,
                      icon: Icons.bar_chart_outlined,
                    ),
                    DrawerLink(
                      label: 'الإعدادات',
                      icon: Icons.settings_outlined,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
