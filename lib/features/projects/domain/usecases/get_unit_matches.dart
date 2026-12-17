import '../project.dart';
import '../projects_repository.dart';

/// Ranks the available units for one customer.
class GetUnitMatches {
  const GetUnitMatches(this._repository);

  final ProjectsRepository _repository;

  Future<List<UnitMatch>> call(String customerName) =>
      _repository.fetchMatches(customerName);
}
