import '../../../core/api/api_client.dart';
import '../domain/plan_option.dart';

/// The plan catalogue is public: the signup flow reads it before anyone has an
/// account, and the numbers come from the database, never from the app.
class ApiBillingRepository {
  const ApiBillingRepository(this._client);

  final ApiClient _client;

  Future<List<PlanOption>> fetchPlans() async {
    final ApiResponse response = await _client.get('/billing/plans', auth: false);
    return response.asList.map(PlanOption.fromJson).toList();
  }
}
