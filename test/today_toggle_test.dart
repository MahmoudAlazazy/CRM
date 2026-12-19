import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/di/app_scope.dart';
import 'package:sakna_crm/core/strings/app_strings.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';
import 'package:sakna_crm/core/theme/app_theme_controller.dart';
import 'package:sakna_crm/core/theme/app_theme_scope.dart';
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
import 'package:sakna_crm/features/staff/data/mock_staff_repository.dart';
import 'package:sakna_crm/features/staff/domain/usecases/get_employee_profile.dart';
import 'package:sakna_crm/features/today/domain/today_repository.dart';
import 'package:sakna_crm/features/today/domain/today_task.dart';
import 'package:sakna_crm/features/today/domain/today_work.dart';
import 'package:sakna_crm/features/today/domain/usecases/get_today_work.dart';
import 'package:sakna_crm/features/today/domain/usecases/set_task_done.dart';
import 'package:sakna_crm/features/today/presentation/today_work_screen.dart';

import 'support/mock_home_repository.dart';
import 'support/load_fonts.dart';

/// A stand-in for the server that behaves like it: it remembers what was saved
/// and can be told to fail, so the screen's own rules can be checked.
class FakeTodayRepository implements TodayRepository {
  FakeTodayRepository({this.failSaves = false});

  bool failSaves;
  final List<String> saves = <String>[];
  late List<TodayTask> tasks = <TodayTask>[
    const TodayTask(
      id: 'task-a',
      kind: TodayTaskKind.followUp,
      title: 'متابعة أحمد سامي',
      meta: 'فيلا الشيخ زايد',
      time: '11:30 ص',
    ),
    const TodayTask(
      id: 'task-b',
      kind: TodayTaskKind.viewing,
      title: 'معاينة شقة 140م',
      meta: 'مريم · التجمع الخامس',
      time: '5:00 م',
    ),
  ];

  @override
  Future<TodayWork> getTodayWork() async => TodayWork(
    monthLeads: 3,
    monthDeals: 1,
    replySeconds: 120,
    teamRank: 1,
    teamSize: 2,
    managerMessage: null,
    managerName: null,
    tasks: tasks,
  );

  @override
  Future<TodayTask> setTaskDone(TodayTask task, bool done) async {
    if (failSaves) {
      throw StateError('server said no');
    }
    saves.add('${task.id}:$done');
    final TodayTask saved = task.copyWith(isDone: done);
    tasks = tasks
        .map((TodayTask item) => item.id == saved.id ? saved : item)
        .toList();
    return saved;
  }
}

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(
    WidgetTester tester,
    SessionController session,
    FakeTodayRepository today,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      AppThemeScope(
        controller: AppThemeController(),
        child: AppScope(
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
            getTodayWork: GetTodayWork(today),
            setTaskDone: SetTaskDone(today),
            getAgenda: GetAgenda(MockAgendaRepository()),
            createAppointment: CreateAppointment(MockAgendaRepository()),
            recordAppointmentResult: RecordAppointmentResult(
              MockAgendaRepository(),
            ),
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
            home: const TodayWorkScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<SessionController> signedIn() async {
    final MockSessionRepository repository = MockSessionRepository();
    final SessionController session = SessionController(
      getSession: GetSession(repository),
      setRole: SetRole(repository),
      signIn: SignIn(repository),
      signOutAction: SignOut(repository),
    );
    await session.load();
    await session.signInWith('sales@company.com', 'sakna123');
    return session;
  }

  testWidgets('ticking a task saves it on the server and keeps the tick', (
    WidgetTester tester,
  ) async {
    final FakeTodayRepository today = FakeTodayRepository();
    await pump(tester, await signedIn(), today);

    expect(today.saves, isEmpty);
    final Finder box = find.descendant(
      of: find.ancestor(
        of: find.text('متابعة أحمد سامي'),
        matching: find.byType(Row),
      ).first,
      matching: find.byType(GestureDetector),
    );
    await tester.tap(box.first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(today.saves, <String>['task-a:true']);
    // The server's answer is what the screen shows: the task it returned is done.
    expect(today.tasks.first.isDone, isTrue);
  });

  testWidgets('a failed save leaves the task as it was and says so', (
    WidgetTester tester,
  ) async {
    final FakeTodayRepository today = FakeTodayRepository(failSaves: true);
    await pump(tester, await signedIn(), today);

    final Finder box = find.descendant(
      of: find.ancestor(
        of: find.text('معاينة شقة 140م'),
        matching: find.byType(Row),
      ).first,
      matching: find.byType(GestureDetector),
    );
    await tester.tap(box.first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(today.saves, isEmpty);
    expect(find.text(AppStrings.todayToggleFailed), findsOneWidget);
  });
}
