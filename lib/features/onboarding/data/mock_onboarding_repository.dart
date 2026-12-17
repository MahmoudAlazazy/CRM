import '../domain/onboarding_draft.dart';
import '../domain/onboarding_repository.dart';
import '../domain/setup_options.dart';
import 'mock_onboarding_data.dart';

/// In-memory setup source. Nothing leaves the device in the design preview.
class MockOnboardingRepository implements OnboardingRepository {
  const MockOnboardingRepository();

  @override
  Future<SetupOptions> fetchSetupOptions() async {
    return const SetupOptions(
      realEstateStages: MockOnboardingData.realEstateStages,
      timezones: MockOnboardingData.timezones,
      teamSizes: MockOnboardingData.teamSizes,
      lateReplyTargets: MockOnboardingData.lateReplyTargets,
    );
  }

  @override
  Future<void> complete(OnboardingDraft draft) async {}
}
