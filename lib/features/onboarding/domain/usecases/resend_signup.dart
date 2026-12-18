import '../../data/api_onboarding_repository.dart';
import '../signup_start.dart';

/// Asks for a fresh confirmation code.
class ResendSignup {
  const ResendSignup(this._repository);

  final ApiOnboardingRepository _repository;

  Future<SignupStart> call(String verificationId) =>
      _repository.resendSignup(verificationId);
}
