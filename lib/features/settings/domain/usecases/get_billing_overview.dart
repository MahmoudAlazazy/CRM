import '../../../onboarding/data/api_billing_repository.dart';
import '../billing_overview.dart';

/// Reads the company's subscription, its counters and the plan catalogue.
class GetBillingOverview {
  const GetBillingOverview(this._repository);

  final ApiBillingRepository _repository;

  Future<BillingOverview> call() => _repository.fetchOverview();
}
