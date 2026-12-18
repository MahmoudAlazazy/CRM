import 'app_role.dart';
import 'session.dart';

abstract interface class SessionRepository {
  Future<Session> current();

  /// Returns the session for these credentials, or null when they are wrong.
  Future<Session?> signIn(String email, String password);

  /// Ends the session on the server and drops the stored tokens.
  Future<void> signOut();

  /// Used by the role-matrix test harness only; the app never changes its own role.
  Future<void> saveRole(AppRole role);
}
