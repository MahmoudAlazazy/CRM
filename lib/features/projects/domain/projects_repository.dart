import 'project.dart';

/// Source of projects, their units and the customer matching.
abstract interface class ProjectsRepository {
  Future<List<Project>> fetchProjects();

  Future<List<Unit>> fetchUnits(String projectId);

  Future<List<UnitMatch>> fetchMatches(String customerName);

  Future<void> markMatchSent(String unitCode);
}
