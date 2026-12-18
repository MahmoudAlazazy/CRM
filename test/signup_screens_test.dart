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
import 'package:sakna_crm/features/onboarding/data/api_billing_repository.dart';
import 'package:sakna_crm/features/onboarding/data/api_onboarding_repository.dart';
import 'package:sakna_crm/features/onboarding/data/mock_onboarding_repository.dart';
import 'package:sakna_crm/features/onboarding/domain/signup_start.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/resend_signup.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/start_signup.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/verify_signup.dart';
import 'package:sakna_crm/features/onboarding/presentation/verify_email_screen.dart';
import 'package:sakna_crm/features/onboarding/domain/onboarding_draft.dart';
import 'package:sakna_crm/features/onboarding/domain/plan_option.dart';
import 'package:sakna_crm/features/onboarding/domain/setup_options.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/get_plans.dart';
import 'package:sakna_crm/features/onboarding/domain/usecases/get_setup_options.dart';
import 'package:sakna_crm/features/onboarding/presentation/assignment_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/company_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/goals_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/industry_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/plans_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/ready_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/register_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/team_screen.dart';
import 'package:sakna_crm/features/onboarding/presentation/whatsapp_screen.dart';
import 'package:sakna_crm/features/projects/data/mock_projects_repository.dart';
import 'package:sakna_crm/features/projects/domain/usecases/get_projects.dart';
import 'package:sakna_crm/features/projects/domain/usecases/get_unit_matches.dart';
import 'package:sakna_crm/features/projects/domain/usecases/get_units.dart';
import 'package:sakna_crm/features/projects/domain/usecases/send_unit_match.dart';
import 'package:sakna_crm/features/staff/data/mock_staff_repository.dart';
import 'package:sakna_crm/features/staff/domain/usecases/get_employee_profile.dart';
import 'package:sakna_crm/features/today/data/mock_today_repository.dart';
import 'package:sakna_crm/features/today/domain/usecases/get_today_work.dart';

import 'support/load_fonts.dart';
import 'support/screenshot_frame.dart';

/// The signup flow as the person sees it: behaviour of the plan step plus a
/// picture of every step.
///   flutter test test/signup_screens_test.dart --update-goldens

class _FakeBilling extends ApiBillingRepository {
  _FakeBilling({this.fail = false, List<PlanOption>? plans})
    : _plans = plans,
      super(ApiClient(baseUrl: ''));

  final bool fail;
  final List<PlanOption>? _plans;

  static const List<PlanOption> catalogue = <PlanOption>[
    PlanOption(
      code: 'trial',
      name: 'تجربة',
      tagline: '٣٠ يوم تجرب كل حاجة',
      monthlyPrice: 0,
      yearlyPrice: 0,
      currency: 'EGP',
      trialDays: 30,
      limits: <String>['3 مستخدم', '500 عميل', '500 رسالة/شهر'],
      features: <String>[],
    ),
    PlanOption(
      code: 'growth',
      name: 'نمو',
      tagline: 'فريق بيسخن والأتمتة شغالة',
      monthlyPrice: 5000,
      yearlyPrice: 50000,
      currency: 'EGP',
      trialDays: 14,
      limits: <String>['15 مستخدم', '10000 عميل', '20000 رسالة/شهر'],
      features: <String>['أتمتة وبث'],
    ),
    PlanOption(
      code: 'pro',
      name: 'احترافي',
      tagline: 'من غير أي حدود',
      monthlyPrice: 9000,
      yearlyPrice: 90000,
      currency: 'EGP',
      trialDays: 14,
      limits: <String>['مستخدمين بلا حد', 'عملاء بلا حد', 'رسائل بلا حد'],
      features: <String>['ذكاء اصطناعي'],
    ),
  ];

  @override
  Future<List<PlanOption>> fetchPlans() async {
    if (fail) {
      throw const ApiUnreachable('تعذّر الاتصال بالسيرفر. راجع الإنترنت وجرّب تاني.');
    }
    return _plans ?? catalogue;
  }
}

/// Stands in for the server's signup-code endpoints.
class _FakeSignup extends ApiOnboardingRepository {
  _FakeSignup({this.failStart = false}) : super(client: ApiClient(baseUrl: ''));

  final bool failStart;
  OnboardingDraft? startedDraft;
  String? startedFor;
  String? verifiedId;
  String? verifiedCode;
  int resends = 0;

  @override
  Future<SignupStart> startSignup(OnboardingDraft draft) async {
    if (failStart) {
      throw const ApiUnreachable('تعذّر الاتصال بالسيرفر. راجع الإنترنت وجرّب تاني.');
    }
    startedDraft = draft;
    startedFor = draft.workEmail;
    return const SignupStart(
      verificationId: 'verification-1',
      message: 'بعتنالك كود من ٦ أرقام على new-owner@example.com.',
      sandbox: true,
    );
  }

  @override
  Future<void> verifySignup({
    required String verificationId,
    required String code,
  }) async {
    verifiedId = verificationId;
    verifiedCode = code;
  }

  @override
  Future<SignupStart> resendSignup(String verificationId) async {
    resends += 1;
    return const SignupStart(
      verificationId: 'verification-1',
      message: 'بعتنالك كود جديد على new-owner@example.com.',
      sandbox: true,
    );
  }
}

class _RecordingOnboarding extends MockOnboardingRepository {
  String? planCode;
  String? billingCycle;
  int calls = 0;

  @override
  Future<void> complete(OnboardingDraft draft) async {
    calls += 1;
    planCode = draft.planCode;
    billingCycle = draft.billingCycle;
  }
}

const OnboardingDraft _draft = OnboardingDraft(
  ownerName: 'محمود العزازي',
  workEmail: 'new-owner@example.com',
  phone: '01012345678',
  password: 'Nile2026pass1',
  companyName: 'شركة النخبة للتطوير',
  city: 'القاهرة',
  timezone: 'Africa/Cairo',
  teamSize: '3-10',
  workStart: '09:00',
  workEnd: '18:00',
  stages: <String>['جديد', 'معاينة', 'تفاوض'],
  goalAmount: '2000000',
);

const SetupOptions _options = SetupOptions(
  realEstateStages: <String>['جديد', 'معاينة'],
  timezones: <String>['Africa/Cairo'],
  teamSizes: <String>['3-10'],
  lateReplyTargets: <String>['15'],
);

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    ApiBillingRepository? billing,
    _RecordingOnboarding? onboarding,
    _FakeSignup? signup,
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
    final ApiBillingRepository billingRepository = billing ?? _FakeBilling();
    final OnboardingDraft recording = _draft;

    await tester.pumpWidget(
      AppThemeScope(
        controller: AppThemeController(),
        child: AppScope(
          session: session,
          dependencies: AppDependencies(
            getHomeOverview: const GetHomeOverview(MockHomeRepository()),
            getLeads: const GetLeads(MockLeadsRepository()),
            getLeadProfile: const GetLeadProfile(MockLeadsRepository()),
            getConversations: const GetConversations(MockConversationRepository()),
            getConversationThread:
                const GetConversationThread(MockConversationRepository()),
            getPipeline: const GetPipeline(MockLeadsRepository()),
            getSetupOptions: const GetSetupOptions(MockOnboardingRepository()),
            completeOnboarding: CompleteOnboarding(onboarding ?? _RecordingOnboarding()),
            startSignup: StartSignup(signup ?? _FakeSignup()),
            verifySignup: VerifySignup(signup ?? _FakeSignup()),
            resendSignup: ResendSignup(signup ?? _FakeSignup()),
            getPlans: GetPlans(billingRepository),
            getEmployeeProfile: const GetEmployeeProfile(MockStaffRepository()),
            getTodayWork: const GetTodayWork(MockTodayRepository()),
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
            theme: AppTheme.build(AppPalette.skyDark),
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
    await tester.pump(const Duration(milliseconds: 300));
    void noop(OnboardingDraft value) {}
    noop(recording);
  }

  testWidgets('the plan step starts on the trial', (WidgetTester tester) async {
    final _FakeSignup signup = _FakeSignup();
    await pump(
      tester,
      const PlansScreen(draft: _draft, options: _options),
      signup: signup,
    );
    await tester.pumpAndSettle();

    expect(find.text('مجانًا'), findsWidgets);

    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();
    expect(find.byType(ReadyScreen), findsOneWidget);

    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();

    // The summary asks for a code; nothing is created before that code comes back.
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    expect(signup.startedFor, 'new-owner@example.com');

    await tester.enterText(find.byType(TextField).first, '123456');
    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(signup.verifiedId, 'verification-1');
    expect(signup.verifiedCode, '123456');
  });

  testWidgets('a paid plan and the yearly switch reach the signup call',
      (WidgetTester tester) async {
    final _FakeSignup signup = _FakeSignup();
    // The paid plan is shown first so the tap lands on a card that is on screen.
    await pump(
      tester,
      const PlansScreen(draft: _draft, options: _options),
      billing: _FakeBilling(
        plans: <PlanOption>[
          _FakeBilling.catalogue[1],
          _FakeBilling.catalogue[0],
        ],
      ),
      signup: signup,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('سنوي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نمو'));
    await tester.pumpAndSettle();
    expect(find.textContaining('الباقة المختارة'), findsOneWidget);

    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();

    expect(signup.startedDraft?.planCode, 'growth');
    expect(signup.startedDraft?.billingCycle, 'yearly');
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
  });

  testWidgets('a catalogue that cannot be read says so and does not move on',
      (WidgetTester tester) async {
    await pump(
      tester,
      const PlansScreen(draft: _draft, options: _options),
      billing: _FakeBilling(fail: true),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ReadyScreen), findsNothing);
    // The screen shows the reason the API layer gave, not a generic line.
    expect(
      find.textContaining('تعذّر الاتصال بالسيرفر'),
      findsOneWidget,
    );
    expect(find.text('حاول تاني'), findsOneWidget);
  });

  Future<void> shot(
    WidgetTester tester,
    Widget screen,
    String name, {
    ApiBillingRepository? billing,
  }) async {
    await pump(tester, screen, billing: billing);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/signup/$name.png'),
    );
  }

  testWidgets('screenshot: account step', (WidgetTester tester) async {
    await shot(tester, const RegisterScreen(), '01-account');
  });

  testWidgets('screenshot: company step', (WidgetTester tester) async {
    await shot(tester, const CompanyScreen(draft: _draft, options: _options), '02-company');
  });

  testWidgets('screenshot: industry step', (WidgetTester tester) async {
    await shot(tester, const IndustryScreen(draft: _draft, options: _options), '03-industry');
  });

  testWidgets('screenshot: goals step', (WidgetTester tester) async {
    await shot(tester, const GoalsScreen(draft: _draft, options: _options), '04-goals');
  });

  testWidgets('screenshot: team step', (WidgetTester tester) async {
    await shot(tester, const TeamScreen(draft: _draft, options: _options), '05-team');
  });

  testWidgets('screenshot: whatsapp step', (WidgetTester tester) async {
    await shot(tester, const WhatsappScreen(draft: _draft, options: _options), '06-whatsapp');
  });

  testWidgets('screenshot: assignment step', (WidgetTester tester) async {
    await shot(tester, const AssignmentScreen(draft: _draft, options: _options), '07-assignment');
  });

  testWidgets('the verify step refuses a short code and asks for a new one later',
      (WidgetTester tester) async {
    final _FakeSignup signup = _FakeSignup();
    await pump(
      tester,
      const VerifyEmailScreen(draft: _draft, verificationId: 'verification-1'),
      signup: signup,
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '12');
    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('الكود ٦ أرقام.'), findsOneWidget);
    expect(signup.verifiedCode, isNull);

    expect(find.textContaining('ابعته تاني بعد'), findsOneWidget);
    await tester.pump(const Duration(seconds: 61));
    expect(find.text('ابعته تاني'), findsOneWidget);
    await tester.tap(find.text('ابعته تاني'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(signup.resends, 1);
  });

  testWidgets('screenshot: verify email step', (WidgetTester tester) async {
    await pump(
      tester,
      const VerifyEmailScreen(
        draft: _draft,
        verificationId: 'verification-1',
        sandbox: true,
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/signup/11-verify-email.png'),
    );
  });

  testWidgets('screenshot: plans step', (WidgetTester tester) async {
    await shot(tester, const PlansScreen(draft: _draft, options: _options), '08-plans');
  });

  testWidgets('screenshot: plans error', (WidgetTester tester) async {
    await shot(
      tester,
      const PlansScreen(draft: _draft, options: _options),
      '09-plans-error',
      billing: _FakeBilling(fail: true),
    );
  });

  testWidgets('screenshot: summary step', (WidgetTester tester) async {
    await shot(tester, const ReadyScreen(draft: _draft, options: _options), '10-summary');
  });
}
