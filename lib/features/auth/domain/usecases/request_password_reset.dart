import '../../data/api_password_reset_repository.dart';

/// Asks the server to mail a six-digit reset code and returns the message to show.
class RequestPasswordReset {
  const RequestPasswordReset(this._repository);

  final ApiPasswordResetRepository _repository;

  Future<PasswordResetRequestResult> call(String email) =>
      _repository.requestCode(email);
}
