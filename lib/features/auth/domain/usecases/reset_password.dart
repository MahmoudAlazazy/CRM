import '../../data/api_password_reset_repository.dart';

/// Sets a new password from the mailed code. The server signs every old session out.
class ResetPassword {
  const ResetPassword(this._repository);

  final ApiPasswordResetRepository _repository;

  Future<void> call({
    required String email,
    required String code,
    required String newPassword,
  }) =>
      _repository.reset(email: email, code: code, newPassword: newPassword);
}
