import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/api/api_client.dart';
import 'package:sakna_crm/core/storage/token_store.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';
import 'package:sakna_crm/features/auth/data/api_session_repository.dart';
import 'package:sakna_crm/features/auth/domain/app_permission.dart';
import 'package:sakna_crm/features/auth/domain/app_role.dart';
import 'package:sakna_crm/features/auth/domain/session.dart';
import 'package:sakna_crm/features/auth/domain/usecases/get_session.dart';
import 'package:sakna_crm/features/auth/domain/usecases/set_role.dart';
import 'package:sakna_crm/features/auth/domain/usecases/sign_in.dart';
import 'package:sakna_crm/features/auth/domain/usecases/sign_out.dart';
import 'package:sakna_crm/features/auth/presentation/widgets/login_form.dart';
import 'package:sakna_crm/features/auth/presentation/session_controller.dart';
import 'package:sakna_crm/features/leads/data/api_leads_repository.dart';
import 'package:sakna_crm/features/leads/domain/lead.dart';
import 'package:sakna_crm/features/leads/domain/lead_profile.dart';


/// End-to-end checks of the app against the real server.
///
/// Start the API first (`npm start` in server/), then:
///   flutter test test/api_slice_test.dart
const String baseUrl = String.fromEnvironment(
  'SAKNA_API_URL',
  defaultValue: 'http://127.0.0.1:3000/api/v1',
);
const String password = 'Sakna1234!';

/// The widget-test binding replaces HttpClient with a stub that answers 400;
/// these tests need the real network back.
void realNetwork() => HttpOverrides.global = null;

ApiClient newClient() => ApiClient(baseUrl: baseUrl);

void main() {
  group('auth against the real API', () {
    test('sales signs in with the server-decided role and tenant', () async {
      realNetwork();
      final ApiClient client = newClient();
      final ApiSessionRepository repository =
          ApiSessionRepository(client: client, tokenStore: InMemoryTokenStore());

      final Session? session =
          await repository.signIn('sales@sakna.dev', password);

      expect(session, isNotNull);
      expect(session!.role, AppRole.sales);
      expect(session.account!.company, 'سكنى للعقارات');
      expect(session.account!.name, isNotEmpty);
      expect(session.can(AppPermission.leadsView), isTrue);
      expect(session.can(AppPermission.companySettingsManage), isFalse);
      expect(session.can(AppPermission.leadsEdit), isFalse);
    });

    test('a wrong password is refused', () async {
      realNetwork();
      final ApiClient client = newClient();
      final ApiSessionRepository repository =
          ApiSessionRepository(client: client, tokenStore: InMemoryTokenStore());

      expect(await repository.signIn('sales@sakna.dev', 'wrong-password'), isNull);
    });

    test('the session survives a restart and ends with sign out', () async {
      realNetwork();
      final InMemoryTokenStore store = InMemoryTokenStore();
      final ApiClient first = newClient();
      final ApiSessionRepository firstRepository =
          ApiSessionRepository(client: first, tokenStore: store);
      await firstRepository.signIn('manager@sakna.dev', password);

      // A new process: same keystore, new client.
      final ApiSessionRepository restarted = ApiSessionRepository(
        client: newClient(),
        tokenStore: store,
      );
      final Session restored = await restarted.current();
      expect(restored.role, AppRole.teamManager);
      expect(restored.account, isNotNull);

      await restarted.signOut();
      expect(await store.read(), isNull);
      final Session afterSignOut = await ApiSessionRepository(
        client: newClient(),
        tokenStore: store,
      ).current();
      expect(afterSignOut.account, isNull);
    });

    test('the access token is renewed with the refresh token', () async {
      realNetwork();
      final ApiClient client = newClient();
      final InMemoryTokenStore store = InMemoryTokenStore();
      final ApiSessionRepository repository =
          ApiSessionRepository(client: client, tokenStore: store);
      await repository.signIn('sales@sakna.dev', password);
      final StoredTokens before = (await store.read())!;

      client.accessToken = 'expired-token';
      final ApiResponse me = await client.get('/me');

      expect(me.asObject['user'], isNotNull);
      final StoredTokens after = (await store.read())!;
      expect(after.accessToken, isNot(before.accessToken));
      expect(after.refreshToken, isNot(before.refreshToken));
    });
  });

  group('leads against the real API', () {
    test('the list is the tenant data from the database', () async {
      realNetwork();
      final ApiClient client = newClient();
      final ApiSessionRepository sessions =
          ApiSessionRepository(client: client, tokenStore: InMemoryTokenStore());
      await sessions.signIn('sales@sakna.dev', password);
      final ApiLeadsRepository leads = ApiLeadsRepository(client);

      final List<Lead> rows = await leads.fetchLeads();

      expect(rows, isNotEmpty);
      expect(rows.length, greaterThanOrEqualTo(5));
      expect(rows.map((Lead lead) => lead.name), contains('سارة إبراهيم'));
      final Lead first = rows.first;
      expect(first.id, isNotEmpty);
      expect(first.budget, isNot('بدون ميزانية'));
      expect(first.sourceAndOwner, isNotEmpty);
      expect(first.unitSummary, contains('·'));
    });

    test('the profile and its contact log come from the API', () async {
      realNetwork();
      final ApiClient client = newClient();
      final ApiSessionRepository sessions =
          ApiSessionRepository(client: client, tokenStore: InMemoryTokenStore());
      await sessions.signIn('sales@sakna.dev', password);
      final ApiLeadsRepository leads = ApiLeadsRepository(client);
      final Lead lead = (await leads.fetchLeads()).first;

      final LeadProfile profile = await leads.fetchProfile(lead.id);

      expect(profile.lead.name, lead.name);
      expect(profile.facts, isNotEmpty);
      expect(profile.facts.first.value, isNotEmpty);
    });

    test('sales cannot create a lead (leads.edit is not in its bundle)',
        () async {
      realNetwork();
      final ApiClient client = newClient();
      final ApiSessionRepository sessions =
          ApiSessionRepository(client: client, tokenStore: InMemoryTokenStore());
      await sessions.signIn('sales@sakna.dev', password);

      await expectLater(
        client.post('/leads', body: <String, String>{
          'fullName': 'عميل اختبار',
          'phone': '01000000000',
        }),
        throwsA(
          isA<ApiException>()
              .having((ApiException e) => e.statusCode, 'statusCode', 403),
        ),
      );
    });

    test('another company cannot read this tenant lead', () async {
      realNetwork();
      final ApiClient owner = newClient();
      final ApiSessionRepository sessions = ApiSessionRepository(
        client: owner,
        tokenStore: InMemoryTokenStore(),
      );
      await sessions.signIn('sales@sakna.dev', password);
      final String leadId = (await ApiLeadsRepository(owner).fetchLeads()).first.id;

      final ApiClient nile = newClient();
      final ApiSessionRepository nileSessions = ApiSessionRepository(
        client: nile,
        tokenStore: InMemoryTokenStore(),
      );
      await nileSessions.signIn('owner@nile-estates.dev', password);

      await expectLater(
        nile.get('/leads/$leadId'),
        throwsA(
          isA<ApiException>()
              .having((ApiException e) => e.statusCode, 'statusCode', 404),
        ),
      );
    });
  });

  group('the login form', () {
    testWidgets('hands the typed email and password to the sign-in callback', (
      WidgetTester tester,
    ) async {
      String? email;
      String? password;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(AppPalette.burgundy),
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: SingleChildScrollView(
              child: LoginForm(
                onSubmit: (String typedEmail, String typedPassword) {
                  email = typedEmail;
                  password = typedPassword;
                },
              ),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField).first, 'sales@sakna.dev');
      await tester.enterText(find.byType(TextField).last, 'Sakna1234!');
      await tester.tap(find.text('دخول'));
      await tester.pump();

      expect(email, 'sales@sakna.dev');
      expect(password, 'Sakna1234!');
    });
  });

  group('signing in through the controller', () {
    test('the controller reaches the real API and holds the session', () async {
      realNetwork();
      final ApiSessionRepository repository = ApiSessionRepository(
        client: newClient(),
        tokenStore: InMemoryTokenStore(),
      );
      final SessionController controller = SessionController(
        getSession: GetSession(repository),
        setRole: SetRole(repository),
        signIn: SignIn(repository),
        signOutAction: SignOut(repository),
      );

      final String? error =
          await controller.signInWith('sales@sakna.dev', password);

      expect(error, isNull);
      expect(controller.isSignedIn, isTrue);
      expect(controller.role, AppRole.sales);
      expect(controller.account!.company, 'سكنى للعقارات');
    });

    test('a wrong password comes back as the message under the form', () async {
      realNetwork();
      final ApiSessionRepository repository = ApiSessionRepository(
        client: newClient(),
        tokenStore: InMemoryTokenStore(),
      );
      final SessionController controller = SessionController(
        getSession: GetSession(repository),
        setRole: SetRole(repository),
        signIn: SignIn(repository),
        signOutAction: SignOut(repository),
      );

      final String? error =
          await controller.signInWith('sales@sakna.dev', 'wrong-password');

      // The message is the server's: wrong credentials, or the rate limiter
      // when this file has signed in many times in a minute.
      expect(error, isNotNull);
      expect(error, isNotEmpty);
      expect(controller.isSignedIn, isFalse);
    });
  });
}
