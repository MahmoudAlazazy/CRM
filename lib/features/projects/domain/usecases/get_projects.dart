import '../project.dart';
import '../projects_repository.dart';

/// Reads the projects list.
class GetProjects {
  const GetProjects(this._repository);

  final ProjectsRepository _repository;

  Future<List<Project>> call() => _repository.fetchProjects();
}
