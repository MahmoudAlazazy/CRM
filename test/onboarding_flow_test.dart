import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/api/api_client.dart';
import 'package:sakna_crm/core/di/app_scope.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';
import 'package:sakna_crm/core/theme/app_theme_controller.dart';
import 'package:sakna_crm/core/theme/app_theme_scope.dart';
import 'package:sakna_crm/core/widgets/app_buttons.dart';
import 'package:sakna_crm/features/agenda/data/mock_agenda_repository.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/create_appointment.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/get_agenda.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/record_appointment_result.dart';
import 'package:sakna_crm/features/auth/data/mock_session_repository.dart';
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
import 'package:sakna_crm/features/home/presentation/home_screen.dart';
import 'package:sakna_crm/features/leads/data/mock_leads_repository.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_lead_profile.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_leads.dart';
import 'package:sakna_crm/features/leads/domain/usecases/get_pipeline.dart';
import 'package:sakna_crm/features/onboarding/data/api_onboarding_repository.dart';
import 'package:sakna_crm/features/onboarding/data/mock_onboarding_repository.dart';
import 'package:sakna_crm/features/onboarding/domain/signup_start.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/resend_signup.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/start_signup.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/verify_signup.dart';
import 'package:sakna_crm/features/onboarding/presentation/verify_email_screen.dart';
import 'package:sakna_crm/features/onboarding/domain/onboarding_draft.dart';
import 'package:sakna_crm/features/onboarding/domain/onboarding_repository.dart';
import 'package:sakna_crm/features/onboarding/domain/setup_options.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/get_setup_options.dart';
import 'package:sakna_crm/features/onboarding/presentation/company_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/ready_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/register_screen.dart';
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

/// The signup flow: a company only exists once the server says so, and the
/// workspace never opens before that. `flutter test test/onboarding_flow_test.dart`

/// Stands in for the signup-code endpoints: the form goes up, the code comes back.
class _FakeStartSignup extends ApiOnboardingRepository {
  _FakeStartSignup({this.failure}) : super(client: ApiClient(baseUrl: ''));

  final Object? failure;
  int calls = 0;
  OnboardingDraft? lastDraft;
  String? verifiedCode;

  @override
  Future<SignupStart> startSignup(OnboardingDraft draft) async {
    calls += 1;
    lastDraft = draft;
    if (failure != null) throw failure!;
    return const SignupStart(
      verificationId: 'verification-1',
      message: 'بعتنالك كود من ٦ أرقام على new-owner@example.com.',
      sandbox: false,
    );
  }

  @override
  Future<void> verifySignup({
    required String verificationId,
    required String code,
  }) async {
    verifiedCode = code;
  }

  @override
  Future<SignupStart> resendSignup(String verificationId) async =>
      const SignupStart(
        verificationId: 'verification-1',
        message: 'بعتنالك كود جديد.',
        sandbox: false,
      );
}

class _FakeOnboarding implements OnboardingRepository {
  _FakeOnboarding({this.failure});

  final Object? failure;
  int calls = 0;
  OnboardingDraft? lastDraft;

  @override
  Future<SetupOptions> fetchSetupOptions() =>
      const MockOnboardingRepository().fetchSetupOptions();

  @override
  Future<void> complete(OnboardingDraft draft) async {
    calls += 1;
    lastDraft = draft;
    if (failure != null) throw failure!;
  }
}

const OnboardingDraft _draft = OnboardingDraft(
  ownerName: 'محمود العزازي',
  workEmail: 'new-owner@example.com',
  phone: '01012345678',
  password: 'Nile2026pass1',
  companyName: 'شركة النخبة',
  city: 'القاهرة',
  timezone: 'Africa/Cairo',
);

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(
    WidgetTester tester,
    OnboardingRepository repository,
    Widget screen, {
    _FakeStartSignup? signup,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final MockSessionRepository sessionRepository = MockSessionRepository();
    final SessionController session = SessionController(
      getSession: GetSession(sessionRepository),
      setRole: SetRole(sessionRepository),
      signIn: SignIn(sessionRepository),
      signOutAction: SignOut(sessionRepository),
    );

    const MockHomeRepository home = MockHomeRepository();
    const MockLeadsRepository leads = MockLeadsRepository();
    const MockConversationRepository conversations = MockConversationRepository();
    const MockStaffRepository staff = MockStaffRepository();
    const MockTodayRepository today = MockTodayRepository();
    const MockAgendaRepository agenda = MockAgendaRepository();
    const MockProjectsRepository projects = MockProjectsRepository();

    await tester.pumpWidget(
      AppThemeScope(
        controller: AppThemeController(),
        child: AppScope(
          session: session,
          dependencies: AppDependencies(
            getHomeOverview: const GetHomeOverview(home),
            getLeads: const GetLeads(leads),
            getLeadProfile: const GetLeadProfile(leads),
            getConversations: const GetConversations(conversations),
            getConversationThread: const GetConversationThread(conversations),
            getPipeline: const GetPipeline(leads),
            getSetupOptions: GetSetupOptions(repository),
            completeOnboarding: CompleteOnboarding(repository),
            startSignup: StartSignup(signup ?? _FakeStartSignup()),
            verifySignup: VerifySignup(signup ?? _FakeStartSignup()),
            resendSignup: ResendSignup(signup ?? _FakeStartSignup()),
            getEmployeeProfile: const GetEmployeeProfile(staff),
            getTodayWork: const GetTodayWork(today),
            setTaskDone: SetTaskDone(today),
            getAgenda: const GetAgenda(agenda),
            createAppointment: const CreateAppointment(agenda),
            recordAppointmentResult: RecordAppointmentResult(agenda),
            getProjects: const GetProjects(projects),
            getUnits: const GetUnits(projects),
            getUnitMatches: const GetUnitMatches(projects),
            sendUnitMatch: const SendUnitMatch(projects),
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
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  const SetupOptions options = SetupOptions(
    realEstateStages: <String>[],
    timezones: <String>[],
    teamSizes: <String>[],
    lateReplyTargets: <String>[],
  );

  testWidgets('a failed signup keeps the person on the last step', (WidgetTester tester) async {
    final _FakeStartSignup signup = _FakeStartSignup(
      failure: ApiException(
        statusCode: 409,
        code: 'CONFLICT',
        message: 'هذا البريد مسجل بالفعل. سجّل الدخول أو استخدم بريداً آخر.',
      ),
    );
    await pump(
      tester,
      _FakeOnboarding(),
      const ReadyScreen(draft: _draft, options: options),
      signup: signup,
    );

    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();

    expect(signup.calls, 1);
    expect(find.byType(HomeScreen), findsNothing);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(ReadyScreen), findsOneWidget);
    expect(find.text('هذا البريد مسجل بالفعل. سجّل الدخول أو استخدم بريداً آخر.'), findsOneWidget);
  });

  testWidgets('a network failure also keeps the person on the last step', (WidgetTester tester) async {
    final _FakeStartSignup signup = _FakeStartSignup(
      failure: const ApiUnreachable('تعذر الوصول للسيرفر. راجع الاتصال وحاول تاني.'),
    );
    await pump(
      tester,
      _FakeOnboarding(),
      const ReadyScreen(draft: _draft, options: options),
      signup: signup,
    );

    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsNothing);
    expect(find.text('تعذر الوصول للسيرفر. راجع الاتصال وحاول تاني.'), findsOneWidget);
  });

  testWidgets('the summary asks for the mailed code, and the code opens sign-in',
      (WidgetTester tester) async {
    final _FakeStartSignup signup = _FakeStartSignup();
    await pump(
      tester,
      _FakeOnboarding(),
      const ReadyScreen(draft: _draft, options: options),
      signup: signup,
    );

    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();

    expect(signup.calls, 1);
    expect(signup.lastDraft!.workEmail, 'new-owner@example.com');
    expect(signup.lastDraft!.companyName, 'شركة النخبة');
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    await tester.enterText(find.byType(TextField).first, '123456');
    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(signup.verifiedCode, '123456');
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('the account step refuses an incomplete form and does not move on',
      (WidgetTester tester) async {
    final _FakeOnboarding repository = _FakeOnboarding();
    await pump(tester, repository, const RegisterScreen());

    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();

    expect(find.byType(CompanyScreen), findsNothing);
    expect(repository.calls, 0);
    expect(find.byType(RegisterScreen), findsOneWidget);
  });
}
