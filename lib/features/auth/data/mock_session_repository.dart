import '../domain/app_role.dart';
import '../domain/demo_account.dart';
import '../domain/session.dart';
import '../domain/session_repository.dart';
import 'dev_fixtures/dev_accounts.dart';

/// Demo session: signs in from the dev fixtures and keeps the choice in memory.
class MockSessionRepository implements SessionRepository {
  DemoAccount? _account;

  @override
  Future<Session> current() async =>
      Session(role: _account?.role ?? AppRole.sales, account: _account);

  @override
  Future<Session?> signIn(String email, String password) async {
    final DemoAccount? account = DemoAccounts.byEmail(email);
    if (account == null || account.password != password) {
      return null;
    }
    _account = account;
    return Session(role: account.role, account: account);
  }

  @override
  Future<void> signOut() async => _account = null;

  @override
  Future<void> saveRole(AppRole role) async {
    final DemoAccount? account = _account;
    if (account != null) {
      _account = DemoAccount(
        email: account.email,
        password: account.password,
        name: account.name,
        role: role,
        company: account.company,
        status: account.status,
        lastSeen: account.lastSeen,
        phone: account.phone,
      );
    }
  }
}
