import '../lead.dart';
import '../leads_repository.dart';

/// Reads the sales list.
class GetLeads {
  const GetLeads(this._repository);

  final LeadsRepository _repository;

  Future<List<Lead>> call({
    String? stage,
    String? owner,
    String? source,
    String? query,
  }) =>
      _repository.fetchLeads(stage: stage, owner: owner, source: source, query: query);
}
