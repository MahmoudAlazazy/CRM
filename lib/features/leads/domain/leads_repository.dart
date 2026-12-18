import 'lead.dart';
import 'lead_profile.dart';

/// Source of the leads list and a single lead profile.
abstract interface class LeadsRepository {
  /// The list view. Every filter is answered by the server, so it works for any
  /// number of leads: [stage] is a stage key or id, [owner] a membership id,
  /// `me` or `unassigned`, [source] a source key, and [query] the name search.
  Future<List<Lead>> fetchLeads({
    String? stage,
    String? owner,
    String? source,
    String? query,
  });

  /// Every lead that appears on the kanban board, including the ones owned by
  /// other sales agents that the list view does not show.
  Future<List<Lead>> fetchPipelineLeads();

  Future<LeadProfile> fetchProfile(String leadId);
}
