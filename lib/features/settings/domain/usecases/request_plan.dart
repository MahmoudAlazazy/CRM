import '../../../onboarding/data/api_billing_repository.dart';

/// Sends a subscription request to the platform owner.
class RequestPlan {
  const RequestPlan(this._repository);

  final ApiBillingRepository _repository;

  Future<void> call({required String planCode, required String billingCycle}) =>
      _repository.requestPlan(planCode: planCode, billingCycle: billingCycle);
}
