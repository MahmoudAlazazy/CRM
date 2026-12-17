import '../session.dart';
import '../session_repository.dart';

class SignIn {
  const SignIn(this._repository);

  final SessionRepository _repository;

  Future<Session?> call(String email, String password) =>
      _repository.signIn(email, password);
}
