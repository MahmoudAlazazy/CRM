import '../../data/api_billing_repository.dart';
import '../plan_option.dart';

/// Reads the plan catalogue for the signup step.
class GetPlans {
  const GetPlans(this._repository);

  final ApiBillingRepository _repository;

  Future<List<PlanOption>> call() => _repository.fetchPlans();
}
