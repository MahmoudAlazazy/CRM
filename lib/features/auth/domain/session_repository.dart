import 'app_role.dart';
import 'session.dart';

abstract interface class SessionRepository {
  Future<Session> current();

  /// Returns the session for these credentials, or null when they are wrong.
  Future<Session?> signIn(String email, String password);

  Future<void> saveRole(AppRole role);
}
