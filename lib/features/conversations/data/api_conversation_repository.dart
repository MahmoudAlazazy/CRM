import '../../../core/api/api_client.dart';
import '../domain/conversation.dart';
import '../domain/conversation_repository.dart';

/// The inbox and its threads, read from the server.
class ApiConversationRepository implements ConversationRepository {
  ApiConversationRepository(this._client);

  final ApiClient _client;

  Future<List<Map<String, dynamic>>> _rows(String path, {Map<String, Object?>? query}) async {
    final ApiResponse response = await _client.get(path, query: query);
    final List<dynamic> data =
        (response.asObject['data'] as List<dynamic>?) ?? <dynamic>[];
    return data.map((dynamic row) => row as Map<String, dynamic>).toList();
  }

  @override
  Future<List<Conversation>> fetchConversations() async {
    final List<Map<String, dynamic>> rows = await _rows('/conversations');
    return rows.map(_conversation).toList();
  }

  @override
  Future<ConversationThread> fetchThread(String conversationId) async {
    final ApiResponse response = await _client.get('/conversations/$conversationId');
    final Map<String, dynamic> data = response.asObject['data'] as Map<String, dynamic>;
    final List<dynamic> messages = (data['messages'] as List<dynamic>?) ?? <dynamic>[];
    return ConversationThread(
      conversation: _conversation(data),
      entries: messages.map((dynamic row) {
        final Map<String, dynamic> message = row as Map<String, dynamic>;
        final bool outgoing = message['direction'] == 'out';
        return ChatEntry(
          kind: outgoing ? ChatEntryKind.outgoing : ChatEntryKind.incoming,
          text: (message['body'] as String?) ?? '',
          timeLabel: _time(message['sentAt'] as String?),
          authorName: outgoing ? 'الفريق' : null,
        );
      }).toList(),
      snoozedLabel: null,
    );
  }

  /// Sends a reply on the server and returns the entry to show.
  Future<ChatEntry> reply(String conversationId, String body) async {
    final ApiResponse response = await _client.post(
      '/conversations/$conversationId/messages',
      body: <String, Object?>{'body': body},
    );
    final Map<String, dynamic> data = response.asObject['data'] as Map<String, dynamic>;
    return ChatEntry(
      kind: ChatEntryKind.outgoing,
      text: (data['body'] as String?) ?? body,
      timeLabel: _time(data['sentAt'] as String?),
      authorName: 'الفريق',
    );
  }

  Conversation _conversation(Map<String, dynamic> row) {
    final String name = (row['contactName'] as String?)?.isNotEmpty == true
        ? row['contactName'] as String
        : (row['phoneE164'] as String?) ?? '';
    return Conversation(
      id: (row['id'] as String?) ?? '',
      leadId: (row['leadId'] as String?) ?? '',
      leadName: name,
      initial: name.isEmpty ? '؟' : name.substring(0, 1),
      lastMessage: (row['lastMessage'] as String?) ?? '',
      timeLabel: _time(row['lastMessageAt'] as String?),
      channel: ConversationChannel.whatsapp,
      stage: '',
      ownerName: '',
      unreadCount: (row['unreadCount'] as num?)?.toInt() ?? 0,
      isMine: false,
      isHelping: false,
      isUnassigned: (row['leadId'] as String?) == null,
      isSnoozed: false,
      isClosed: row['status'] == 'closed' || row['status'] == 'archived',
    );
  }

  /// A short Arabic clock label from an ISO timestamp.
  static String _time(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    final DateTime? at = DateTime.tryParse(iso)?.toLocal();
    if (at == null) return '';
    final String hour = at.hour.toString().padLeft(2, '0');
    final String minute = at.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
