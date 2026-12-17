import '../project.dart';
import '../projects_repository.dart';

/// Reads the units of one project.
class GetUnits {
  const GetUnits(this._repository);

  final ProjectsRepository _repository;

  Future<List<Unit>> call(String projectId) =>
      _repository.fetchUnits(projectId);
}
