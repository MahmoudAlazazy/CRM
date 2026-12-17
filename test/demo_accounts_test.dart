import 'package:flutter_test/flutter_test.dart';
import 'package:sakna_crm/features/auth/data/dev_fixtures/dev_accounts.dart';
import 'package:sakna_crm/features/auth/data/mock_session_repository.dart';
import 'package:sakna_crm/features/auth/domain/app_role.dart';
import 'package:sakna_crm/features/auth/domain/demo_account.dart';
import 'package:sakna_crm/features/auth/domain/session.dart';
import 'package:sakna_crm/features/auth/domain/usecases/sign_in.dart';
import 'package:sakna_crm/features/auth/presentation/landing_screen.dart';
import 'package:sakna_crm/features/console/presentation/console_companies_screen.dart';
import 'package:sakna_crm/features/home/presentation/home_screen.dart';
import 'package:sakna_crm/features/today/presentation/today_work_screen.dart';

void main() {
  const Map<String, AppRole> accounts = <String, AppRole>{
    'owner@company.com': AppRole.companyOwner,
    'manager@company.com': AppRole.teamManager,
    'sales@company.com': AppRole.sales,
    'assistant@company.com': AppRole.assistant,
    'system@instinct.com': AppRole.systemOwner,
  };

  group('demo accounts', () {
    test('the five accounts exist with the shared password', () {
      expect(DemoAccounts.all.length, accounts.length);
      for (final MapEntry<String, AppRole> entry in accounts.entries) {
        final DemoAccount? account = DemoAccounts.byEmail(entry.key);
        expect(account, isNotNull, reason: entry.key);
        expect(account!.password, 'sakna123', reason: entry.key);
        expect(account.role, entry.value, reason: entry.key);
        expect(account.company, isNotEmpty, reason: entry.key);
      }
    });

    test('each account signs in and comes back with its own role', () async {
      for (final MapEntry<String, AppRole> entry in accounts.entries) {
        final Session? session = await SignIn(
          MockSessionRepository(),
        ).call(entry.key, 'sakna123');
        expect(session, isNotNull, reason: entry.key);
        expect(session!.role, entry.value, reason: entry.key);
        expect(session.account?.email, entry.key, reason: entry.key);
      }
    });

    test('a wrong password is refused', () async {
      final Session? session = await SignIn(
        MockSessionRepository(),
      ).call('owner@company.com', 'wrong');
      expect(session, isNull);
    });
  });

  group('landing screen', () {
    test('the system owner starts on the console', () {
      expect(
        landingScreenFor(const Session(role: AppRole.systemOwner)),
        isA<ConsoleCompaniesScreen>(),
      );
    });

    test('the owner and the manager start on the dashboard', () {
      expect(
        landingScreenFor(const Session(role: AppRole.companyOwner)),
        isA<HomeScreen>(),
      );
      expect(
        landingScreenFor(const Session(role: AppRole.teamManager)),
        isA<HomeScreen>(),
      );
    });

    test('sales and assistant start on today work', () {
      expect(
        landingScreenFor(const Session(role: AppRole.sales)),
        isA<TodayWorkScreen>(),
      );
      expect(
        landingScreenFor(const Session(role: AppRole.assistant)),
        isA<TodayWorkScreen>(),
      );
    });
  });
}
