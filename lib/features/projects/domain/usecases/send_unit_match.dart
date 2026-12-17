import '../projects_repository.dart';

/// Marks a matched unit as sent to the customer on WhatsApp.
class SendUnitMatch {
  const SendUnitMatch(this._repository);

  final ProjectsRepository _repository;

  Future<void> call(String unitCode) => _repository.markMatchSent(unitCode);
}
