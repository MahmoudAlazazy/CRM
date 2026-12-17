import '../domain/conversation.dart';
import '../domain/conversation_repository.dart';
import 'mock_conversation_data.dart';

/// In-memory demo inbox. No network calls in phase 1.
class MockConversationRepository implements ConversationRepository {
  const MockConversationRepository();

  @override
  Future<List<Conversation>> fetchConversations() async =>
      MockConversationData.conversations;

  @override
  Future<ConversationThread> fetchThread(String conversationId) async {
    if (conversationId == MockConversationData.mariamConversationId) {
      return MockConversationData.mariamThread;
    }
    final Conversation conversation = MockConversationData.conversations
        .firstWhere((Conversation item) => item.id == conversationId);
    return ConversationThread(
      conversation: conversation,
      snoozedLabel: null,
      entries: <ChatEntry>[
        ChatEntry(
          kind: ChatEntryKind.incoming,
          text: conversation.lastMessage,
          timeLabel: conversation.timeLabel,
        ),
      ],
    );
  }
}
