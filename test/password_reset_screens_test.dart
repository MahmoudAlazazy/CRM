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
import 'package:sakna_crm/features/agenda/data/mock_agenda_repository.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/create_appointment.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/get_agenda.dart';
import 'package:sakna_crm/features/agenda/domain/usecases/record_appointment_result.dart';
import 'package:sakna_crm/features/auth/data/api_password_reset_repository.dart';
import 'package:sakna_crm/features/auth/data/mock_session_repository.dart';
import 'package:sakna_crm/features/auth/domain/usecases/get_session.dart';
import 'package:sakna_crm/features/auth/domain/usecases/request_password_reset.dart';
import 'package:sakna_crm/features/auth/domain/usecases/reset_password.dart';
import 'package:sakna_crm/features/auth/domain/usecases/set_role.dart';
import 'package:sakna_crm/features/auth/domain/usecases/sign_in.dart';
import 'package:sakna_crm/features/auth/domain/usecases/sign_out.dart';
import 'package:sakna_crm/features/auth/presentation/forgot_password_screen.dart';
import 'package:sakna_crm/features/auth/presentation/reset_password_screen.dart';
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
import 'package:sakna_crm/features/staff/data/mock_staff_repository.dart';
import 'package:sakna_crm/features/staff/domain/usecases/get_employee_profile.dart';
import 'package:sakna_crm/features/today/data/mock_today_repository.dart';
import 'package:sakna_crm/features/today/domain/usecases/get_today_work.dart';
import 'package:sakna_crm/features/today/domain/usecases/set_task_done.dart';

import 'support/load_fonts.dart';
import 'support/screenshot_frame.dart';

/// Forgot / reset password as the person sees it: behaviour plus a picture of
/// both screens.
///   flutter test test/password_reset_screens_test.dart --update-goldens

class _FakeReset extends ApiPasswordResetRepository {
  _FakeReset({this.delivery = PasswordResetDelivery.sent})
      : super(ApiClient(baseUrl: ''));

  final PasswordResetDelivery delivery;
  String? requestedEmail;
  String? resetCode;
  String? resetPassword;

  @override
  Future<PasswordResetRequestResult> requestCode(String email) async {
    requestedEmail = email;
    return PasswordResetRequestResult(
      message: 'إذا كان البريد مسجّلًا عندنا، وصلك كود من ٦ أرقام. الكود صالح ٣٠ دقيقة.',
      delivery: delivery,
    );
  }

  @override
  Future<void> reset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    resetCode = code;
    resetPassword = newPassword;
  }
}

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    _FakeReset? repository,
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
    final _FakeReset fake = repository ?? _FakeReset();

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
            completeOnboarding: CompleteOnboarding(MockOnboardingRepository()),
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
            requestPasswordReset: RequestPasswordReset(fake),
            resetPassword: ResetPassword(fake),
          ),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(AppPalette.sky),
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
  }

  testWidgets('an empty address is refused before any call',
      (WidgetTester tester) async {
    final _FakeReset fake = _FakeReset();
    await pump(tester, const ForgotPasswordScreen(), repository: fake);
    await tester.tap(find.text('ابعت الكود'));
    await tester.pumpAndSettle();
    expect(find.text('اكتب بريد إلكتروني صحيح.'), findsOneWidget);
    expect(fake.requestedEmail, isNull);
  });

  testWidgets('a valid address asks the server and opens the code screen',
      (WidgetTester tester) async {
    final _FakeReset fake = _FakeReset();
    await pump(tester, const ForgotPasswordScreen(), repository: fake);
    await tester.enterText(find.byType(TextField).first, 'owner@sakna.dev');
    await tester.tap(find.text('ابعت الكود'));
    await tester.pumpAndSettle();

    expect(fake.requestedEmail, 'owner@sakna.dev');
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
  });

  testWidgets('the sandbox notice shows when the mailer cannot reach the address',
      (WidgetTester tester) async {
    await pump(
      tester,
      const ForgotPasswordScreen(),
      repository: _FakeReset(delivery: PasswordResetDelivery.sandbox),
    );
    await tester.enterText(find.byType(TextField).first, 'someone@example.com');
    await tester.tap(find.text('ابعت الكود'));
    await tester.pumpAndSettle();
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
    expect(find.textContaining('بريد صاحب الحساب'), findsWidgets);
  });

  testWidgets('the code screen refuses a mismatched confirmation',
      (WidgetTester tester) async {
    final _FakeReset fake = _FakeReset();
    await pump(
      tester,
      const ResetPasswordScreen(email: 'owner@sakna.dev'),
      repository: fake,
    );
    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '123456');
    await tester.enterText(fields.at(1), 'Sakna1234!');
    await tester.enterText(fields.at(2), 'Sakna12345!');
    await tester.tap(find.text('تعيين كلمة المرور'));
    await tester.pumpAndSettle();
    expect(find.text('كلمتا المرور مش متطابقتين.'), findsOneWidget);
    expect(fake.resetCode, isNull);
  });

  testWidgets('the code screen sends the code and the new password',
      (WidgetTester tester) async {
    final _FakeReset fake = _FakeReset();
    await pump(
      tester,
      const ResetPasswordScreen(email: 'owner@sakna.dev'),
      repository: fake,
    );
    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '123456');
    await tester.enterText(fields.at(1), 'Sakna1234!');
    await tester.enterText(fields.at(2), 'Sakna1234!');
    await tester.tap(find.text('تعيين كلمة المرور'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(fake.resetCode, '123456');
    expect(fake.resetPassword, 'Sakna1234!');
    expect(find.text('تم تعيين كلمة المرور'), findsOneWidget);
  });

  testWidgets('the resend link waits for its countdown, then asks for a new code',
      (WidgetTester tester) async {
    final _FakeReset fake = _FakeReset();
    await pump(
      tester,
      const ResetPasswordScreen(email: 'owner@sakna.dev'),
      repository: fake,
    );
    expect(find.textContaining('ابعته تاني بعد'), findsOneWidget);
    expect(fake.requestedEmail, isNull);

    await tester.pump(const Duration(seconds: 61));
    expect(find.text('ابعته تاني'), findsOneWidget);

    await tester.tap(find.text('ابعته تاني'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(fake.requestedEmail, 'owner@sakna.dev');
    expect(find.textContaining('ابعته تاني بعد'), findsOneWidget);
  });

  testWidgets('screenshot: forgot password', (WidgetTester tester) async {
    await pump(tester, const ForgotPasswordScreen());
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/forgot/01-forgot.png'),
    );
  });

  testWidgets('screenshot: code and new password', (WidgetTester tester) async {
    await pump(tester, const ResetPasswordScreen(email: 'owner@sakna.dev'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/forgot/02-reset.png'),
    );
  });
}
