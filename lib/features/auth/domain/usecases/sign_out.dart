import '../session_repository.dart';

/// Ends the session on the server and forgets the tokens on the device.
class SignOut {
  const SignOut(this._repository);

  final SessionRepository _repository;

  Future<void> call() => _repository.signOut();
}
