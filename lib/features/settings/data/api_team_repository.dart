import '../../../core/api/api_client.dart';

/// Team administration against the server: roles and invitations.
class ApiTeamRepository {
  ApiTeamRepository(this._client);

  final ApiClient _client;

  Future<void> createRole({required String name, String? description}) async {
    await _client.post('/roles', body: <String, Object?>{
      'name': name,
      if (description != null && description.trim().isNotEmpty)
        'description': description.trim(),
    });
  }

  Future<void> invite({required String email, required String roleKey}) async {
    await _client.post('/memberships/invite', body: <String, Object?>{
      'email': email.trim(),
      'roleKey': roleKey,
    });
  }
}
