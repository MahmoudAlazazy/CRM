import '../../../core/api/api_client.dart';
import '../domain/onboarding_draft.dart';
import '../domain/team_member.dart';
import '../domain/onboarding_repository.dart';
import '../domain/signup_start.dart';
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

  /// Parks the signup on the server and mails a six-digit code; no account exists yet.
  Future<SignupStart> startSignup(OnboardingDraft draft) async {
    final ApiResponse response = await _client.post(
      '/auth/register/start',
      auth: false,
      body: _payload(draft),
    );
    final Map<String, dynamic> data = response.asObject;
    return SignupStart(
      verificationId: '${data['verificationId']}',
      message: (data['message'] as String?) ?? '',
      sandbox: '${data['delivery']}' != 'sent',
    );
  }

  /// The code creates the company and the owner. No session comes back.
  Future<void> verifySignup({
    required String verificationId,
    required String code,
  }) async {
    await _client.post(
      '/auth/register/verify',
      auth: false,
      body: <String, String>{'verificationId': verificationId, 'code': code},
    );
  }

  /// A fresh code for the same pending signup.
  Future<SignupStart> resendSignup(String verificationId) async {
    final ApiResponse response = await _client.post(
      '/auth/register/resend',
      auth: false,
      body: <String, String>{'verificationId': verificationId},
    );
    final Map<String, dynamic> data = response.asObject;
    return SignupStart(
      verificationId: verificationId,
      message: (data['message'] as String?) ?? '',
      sandbox: '${data['delivery']}' != 'sent',
    );
  }

  Map<String, Object?> _payload(OnboardingDraft draft) => <String, Object?>{
        'ownerName': draft.ownerName,
        'email': draft.workEmail,
        'password': draft.password,
        if (draft.phone.isNotEmpty) 'phone': draft.phone,
        'companyName': draft.companyName,
        if (draft.city.isNotEmpty) 'city': draft.city,
        if (draft.timezone.isNotEmpty) 'timezone': draft.timezone,
        'planCode': draft.planCode,
        'billingCycle': draft.billingCycle,
        if (_goalAmount(draft.goalAmount) != null) 'goalAmount': _goalAmount(draft.goalAmount),
        if (draft.team.isNotEmpty)
          'team': <Map<String, Object?>>[
            for (final TeamMember member in draft.team)
              <String, Object?>{
                'email': member.email,
                'role': member.role.name,
                if (member.teamName.isNotEmpty) 'teamName': member.teamName,
              },
          ],
      };

  /// "5,000,000" or "٥٠٠٠٠٠٠" typed on the goal step becomes a number the server
  /// stores as the company's first goal. Empty or unreadable means no goal.
  static num? _goalAmount(String raw) {
    final String cleaned = raw
        .replaceAll(RegExp(r'[,\s٬]'), '')
        .replaceAllMapped(
          RegExp('[٠-٩]'),
          (Match m) => '${m[0]!.codeUnitAt(0) - 0x0660}',
        );
    if (cleaned.isEmpty) return null;
    return num.tryParse(cleaned);
  }

  @override
  Future<void> complete(OnboardingDraft draft) async {
    await _client.post(
      '/auth/register',
      auth: false,
      body: _payload(draft),
    );
  }
}
