import '../home_overview.dart';
import '../home_repository.dart';

/// Reads everything the home screen needs.
class GetHomeOverview {
  const GetHomeOverview(this._repository);

  final HomeRepository _repository;

  Future<HomeOverview> call() => _repository.fetchOverview();
}
