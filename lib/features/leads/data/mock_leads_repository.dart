import '../domain/lead.dart';
import '../domain/lead_profile.dart';
import '../domain/leads_repository.dart';
import 'mock_leads_data.dart';
import 'mock_pipeline_data.dart';

/// In-memory demo data. No network calls in phase 1.
class MockLeadsRepository implements LeadsRepository {
  const MockLeadsRepository();

  @override
  Future<List<Lead>> fetchLeads({
    String? stage,
    String? owner,
    String? source,
    String? query,
  }) async =>
      MockLeadsData.leads;

  @override
  Future<List<Lead>> fetchPipelineLeads() async => <Lead>[
    ...MockLeadsData.leads,
    ...MockPipelineData.extraLeads,
  ];

  @override
  Future<LeadProfile> fetchProfile(String leadId) async {
    if (leadId == MockLeadsData.mariamId) {
      return MockLeadsData.mariamProfile;
    }
    final Lead lead = MockLeadsData.leads.firstWhere(
      (Lead item) => item.id == leadId,
      orElse: () => MockLeadsData.leads.first,
    );
    return LeadProfile(
      lead: lead,
      heroSubtitle: lead.sourceAndOwner,
      facts: MockLeadsData.mariamProfile.facts,
      matchingUnitsSummary: MockLeadsData.mariamProfile.matchingUnitsSummary,
      contactLog: MockLeadsData.mariamProfile.contactLog,
    );
  }
}
