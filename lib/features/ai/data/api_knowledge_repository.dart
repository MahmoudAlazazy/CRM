import '../../../core/api/api_client.dart';

/// One article the team teaches the assistant.
class KnowledgeArticle {
  const KnowledgeArticle({
    required this.id,
    required this.title,
    required this.body,
    required this.tags,
  });

  final String id;
  final String title;
  final String body;
  final List<String> tags;
}

/// The company's knowledge base, read from the server.
class ApiKnowledgeRepository {
  ApiKnowledgeRepository(this._client);

  final ApiClient _client;

  Future<List<KnowledgeArticle>> list() async {
    final ApiResponse response = await _client.get('/knowledge');
    final List<dynamic> rows =
        (response.asObject['data'] as List<dynamic>?) ?? <dynamic>[];
    return rows.map((dynamic row) {
      final Map<String, dynamic> map = row as Map<String, dynamic>;
      return KnowledgeArticle(
        id: map['id'] as String,
        title: (map['title'] as String?) ?? '',
        body: (map['body'] as String?) ?? '',
        tags: ((map['tags'] as List<dynamic>?) ?? <dynamic>[])
            .map((dynamic tag) => '$tag')
            .toList(),
      );
    }).toList();
  }

  Future<void> create({required String title, required String body}) async {
    await _client.post('/knowledge', body: <String, Object?>{
      'title': title,
      'body': body,
    });
  }

  Future<void> remove(String id) async {
    await _client.delete('/knowledge/$id');
  }
}
