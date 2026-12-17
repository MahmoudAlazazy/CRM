import '../onboarding_repository.dart';
import '../setup_options.dart';

/// Loads the choices shown by the setup steps.
class GetSetupOptions {
  const GetSetupOptions(this._repository);

  final OnboardingRepository _repository;

  Future<SetupOptions> call() => _repository.fetchSetupOptions();
}
