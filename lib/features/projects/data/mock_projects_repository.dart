import '../domain/project.dart';
import '../domain/projects_repository.dart';
import 'mock_projects_data.dart';

/// In-memory projects data. No network calls in phase 1.
class MockProjectsRepository implements ProjectsRepository {
  const MockProjectsRepository();

  static final Set<String> _sent = <String>{};

  @override
  Future<List<Project>> fetchProjects() async => MockProjectsData.projects;

  @override
  Future<List<Unit>> fetchUnits(String projectId) async => MockProjectsData
      .units
      .where((Unit unit) => unit.projectId == projectId)
      .toList();

  @override
  Future<List<UnitMatch>> fetchMatches(String customerName) async {
    final List<UnitMatch> found =
        MockProjectsData.matches[customerName] ?? <UnitMatch>[];
    return found
        .map(
          (UnitMatch match) =>
              match.copyWith(sent: _sent.contains(match.unit.code)),
        )
        .toList();
  }

  @override
  Future<void> markMatchSent(String unitCode) async => _sent.add(unitCode);
}
