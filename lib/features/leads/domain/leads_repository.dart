import 'lead.dart';
import 'lead_profile.dart';

/// Source of the leads list and a single lead profile.
abstract interface class LeadsRepository {
  Future<List<Lead>> fetchLeads();

  /// Every lead that appears on the kanban board, including the ones owned by
  /// other sales agents that the list view does not show.
  Future<List<Lead>> fetchPipelineLeads();

  Future<LeadProfile> fetchProfile(String leadId);
}
