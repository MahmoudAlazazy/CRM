import 'onboarding_draft.dart';
import 'setup_options.dart';

/// Source of the setup choices and the place the finished draft is saved.
abstract interface class OnboardingRepository {
  Future<SetupOptions> fetchSetupOptions();

  Future<void> complete(OnboardingDraft draft);
}
