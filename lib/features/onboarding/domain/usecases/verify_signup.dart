import '../../data/api_onboarding_repository.dart';

/// Confirms the mailed code; the server creates the company and the owner then.
class VerifySignup {
  const VerifySignup(this._repository);

  final ApiOnboardingRepository _repository;

  Future<void> call({required String verificationId, required String code}) =>
      _repository.verifySignup(verificationId: verificationId, code: code);
}
