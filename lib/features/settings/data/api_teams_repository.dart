import '../../../core/api/api_client.dart';
import '../domain/team_summary.dart';

/// Sales teams, read and written on the server.
class ApiTeamsRepository {
  ApiTeamsRepository(this._client);

  final ApiClient _client;

  Future<List<TeamSummary>> fetchTeams() async {
    final ApiResponse response = await _client.get('/teams');
    return response.asList
        .whereType<Map<String, dynamic>>()
        .map(_teamFrom)
        .toList(growable: false);
  }

  Future<void> createTeam(String name, {String? managerMembershipId}) async {
    await _client.post(
      '/teams',
      body: <String, Object?>{
        'name': name,
        if (managerMembershipId != null) 'managerMembershipId': managerMembershipId,
      },
    );
  }

  Future<void> deleteTeam(String teamId) async {
    await _client.delete('/teams/$teamId');
  }

  Future<void> addMember(String teamId, String membershipId) async {
    await _client.post(
      '/teams/$teamId/members',
      body: <String, Object?>{'membershipId': membershipId},
    );
  }

  Future<void> removeMember(String teamId, String membershipId) async {
    await _client.delete('/teams/$teamId/members/$membershipId');
  }

  /// Everyone in the company, so a team can be filled from real people.
  Future<List<TeamCandidate>> fetchCandidates() async {
    final ApiResponse response = await _client.get('/memberships');
    return response.asList.whereType<Map<String, dynamic>>()
        // The server only puts active people in a team, so only offer those.
        .where((Map<String, dynamic> row) => row['status'] == 'active')
        .map((row) {
      final Map<String, dynamic>? user = row['user'] as Map<String, dynamic>?;
      return (
        membershipId: '${row['id']}',
        name: (user?['fullName'] as String?)?.isNotEmpty == true
            ? user!['fullName'] as String
            : '${user?['email'] ?? ''}',
      );
    }).toList(growable: false);
  }

  static TeamSummary _teamFrom(Map<String, dynamic> row) {
    final List<dynamic> members =
        (row['members'] as List<dynamic>?) ?? <dynamic>[];
    return TeamSummary(
      id: '${row['id']}',
      name: (row['name'] as String?) ?? '',
      managerName: (row['managerName'] as String?) ?? '',
      members: members.whereType<Map<String, dynamic>>().map((member) {
        final Map<String, dynamic>? role = member['role'] as Map<String, dynamic>?;
        return TeamMember(
          membershipId: '${member['membershipId']}',
          name: (member['name'] as String?) ?? '',
          roleName: (role?['name'] as String?) ?? '',
          isManager: member['isManager'] == true,
        );
      }).toList(growable: false),
    );
  }
}
