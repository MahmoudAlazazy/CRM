import '../lead_profile.dart';
import '../leads_repository.dart';

/// Reads one lead profile.
class GetLeadProfile {
  const GetLeadProfile(this._repository);

  final LeadsRepository _repository;

  Future<LeadProfile> call(String leadId) => _repository.fetchProfile(leadId);
}
