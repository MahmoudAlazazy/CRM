import '../../data/api_onboarding_repository.dart';
import '../onboarding_draft.dart';
import '../signup_start.dart';

/// Sends the signup form and asks the server to mail a confirmation code.
class StartSignup {
  const StartSignup(this._repository);

  final ApiOnboardingRepository _repository;

  Future<SignupStart> call(OnboardingDraft draft) => _repository.startSignup(draft);
}
