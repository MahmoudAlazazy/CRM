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

  /// Adds a stage to the company's first pipeline (the default board).
  Future<void> createStage(String name) async {
    final ApiResponse pipelines = await _client.get('/pipelines');
    final List<dynamic> list =
        (pipelines.asObject['data'] as List<dynamic>?) ?? <dynamic>[];
    if (list.isEmpty) {
      throw ApiException(
        statusCode: 404,
        code: 'NOT_FOUND',
        message: 'مفيش مسار بيع في الشركة.',
      );
    }
    final String pipelineId = (list.first as Map<String, dynamic>)['id'] as String;
    await _client.post('/pipelines/$pipelineId/stages', body: <String, Object?>{
      'name': name.trim(),
    });
  }

  /// Adds a canned reply the team can reuse.
  Future<void> createReply({required String title, required String body}) async {
    await _client.post('/settings/replies', body: <String, Object?>{
      'title': title.trim(),
      'body': body.trim(),
    });
  }

  /// Adds an extra field to the lead record.
  Future<void> createField(String labelAr) async {
    await _client.post('/settings/fields', body: <String, Object?>{
      'labelAr': labelAr.trim(),
    });
  }

  /// Creates a task on today's list.
  Future<void> createTask(String title) async {
    await _client.post('/tasks', body: <String, Object?>{'title': title.trim()});
  }

  Future<void> invite({required String email, required String roleKey}) async {
    await _client.post('/memberships/invite', body: <String, Object?>{
      'email': email.trim(),
      'roleKey': roleKey,
    });
  }
}
