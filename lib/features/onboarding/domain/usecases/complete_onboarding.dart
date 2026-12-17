import '../onboarding_draft.dart';
import '../onboarding_repository.dart';

/// Saves the finished setup and opens the workspace.
class CompleteOnboarding {
  const CompleteOnboarding(this._repository);

  final OnboardingRepository _repository;

  Future<void> call(OnboardingDraft draft) => _repository.complete(draft);
}
