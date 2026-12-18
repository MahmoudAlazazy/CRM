import '../../../core/api/api_client.dart';
import '../domain/onboarding_draft.dart';
import '../domain/onboarding_repository.dart';
import '../domain/setup_options.dart';
import 'mock_onboarding_repository.dart';

/// The setup choices still come from the design data, but finishing setup now
/// creates the company on the server: one call, and nothing exists until it
/// answers 201. A failure is rethrown so the screen can stay where it is and
/// show the server's message.
class ApiOnboardingRepository implements OnboardingRepository {
  ApiOnboardingRepository({required ApiClient client})
    : _client = client;

  final ApiClient _client;
  static const OnboardingRepository _options = MockOnboardingRepository();

  @override
  Future<SetupOptions> fetchSetupOptions() => _options.fetchSetupOptions();

  @override
  Future<void> complete(OnboardingDraft draft) async {
    await _client.post(
      '/auth/register',
      auth: false,
      body: <String, Object?>{
        'ownerName': draft.ownerName,
        'email': draft.workEmail,
        'password': draft.password,
        if (draft.phone.isNotEmpty) 'phone': draft.phone,
        'companyName': draft.companyName,
        if (draft.city.isNotEmpty) 'city': draft.city,
        if (draft.timezone.isNotEmpty) 'timezone': draft.timezone,
        'planCode': draft.planCode,
        'billingCycle': draft.billingCycle,
      },
    );
  }
}
