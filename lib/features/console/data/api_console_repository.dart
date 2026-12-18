import '../../../core/api/api_client.dart';
import '../domain/subscriber.dart';

/// The platform owner's console against the server: the companies, their
/// plans, the trial and the status.
class ApiConsoleRepository {
  ApiConsoleRepository(this._client);

  final ApiClient _client;

  Future<List<Subscriber>> tenants() async {
    final ApiResponse response = await _client.get('/platform/tenants');
    final List<dynamic> rows =
        (response.asObject['data'] as List<dynamic>?) ?? <dynamic>[];
    return rows
        .map((dynamic row) => Subscriber.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  /// Every plan with its id, code, name and monthly price.
  Future<List<(String, String, String, int)>> plans() async {
    final ApiResponse response = await _client.get('/platform/plans');
    final List<dynamic> rows =
        (response.asObject['data'] as List<dynamic>?) ?? <dynamic>[];
    return rows.map((dynamic row) {
      final Map<String, dynamic> map = row as Map<String, dynamic>;
      return (
        map['id'] as String,
        map['code'] as String,
        map['name'] as String,
        (map['priceMonthly'] as num?)?.toInt() ?? 0,
      );
    }).toList();
  }

  Future<void> assignPlan(String tenantId, String planCode) async {
    await _client.post(
      '/platform/tenants/$tenantId/subscription',
      body: <String, Object?>{'planCode': planCode, 'status': 'active'},
    );
  }

  Future<void> extendTrial(String tenantId, int days) async {
    await _client.post(
      '/platform/tenants/$tenantId/trial',
      body: <String, Object?>{'days': days},
    );
  }

  Future<void> setStatus(String tenantId, String status, String reason) async {
    await _client.patch(
      '/platform/tenants/$tenantId/status',
      body: <String, Object?>{'status': status, 'reason': reason},
    );
  }

  /// Open subscription requests: id, company, plan, price.
  Future<List<(String, String, String, int)>> requests() async {
    final ApiResponse response =
        await _client.get('/platform/subscription-requests');
    final List<dynamic> rows =
        (response.asObject['data'] as List<dynamic>?) ?? <dynamic>[];
    return rows.map((dynamic row) {
      final Map<String, dynamic> map = row as Map<String, dynamic>;
      return (
        map['id'] as String,
        (map['tenantName'] as String?) ?? 'شركة',
        (map['planName'] as String?) ?? 'باقة',
        int.tryParse('${map['priceMonthly'] ?? 0}') ?? 0,
      );
    }).toList();
  }

  Future<void> decideRequest(String id, bool approve) async {
    await _client.post(
      '/platform/subscription-requests/$id/decision',
      body: <String, Object?>{'approve': approve},
    );
  }

  Future<void> updatePlanPrice(String planId, int price) async {
    await _client.patch(
      '/platform/plans/$planId',
      body: <String, Object?>{'priceMonthly': price},
    );
  }
}
