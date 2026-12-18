import '../../../core/api/api_client.dart';
import '../../settings/domain/billing_overview.dart';
import '../domain/plan_option.dart';

/// The plan catalogue is public: the signup flow reads it before anyone has an
/// account, and the numbers come from the database, never from the app.
class ApiBillingRepository {
  const ApiBillingRepository(this._client);

  final ApiClient _client;

  /// The signed-in company's subscription, its counters and the catalogue.
  Future<BillingOverview> fetchOverview() async {
    final ApiResponse response = await _client.get('/billing');
    return BillingOverview.fromJson(response.asObject);
  }

  /// Asks the platform owner for a plan; nothing changes until they decide.
  Future<void> requestPlan({
    required String planCode,
    required String billingCycle,
  }) async {
    await _client.post(
      '/billing/requests',
      body: <String, String>{'planCode': planCode, 'billingCycle': billingCycle},
    );
  }

  Future<List<PlanOption>> fetchPlans() async {
    final ApiResponse response = await _client.get('/billing/plans', auth: false);
    return response.asList.map(PlanOption.fromJson).toList();
  }
}
