import 'conversation.dart';

/// Source of the inbox list and a single thread.
abstract interface class ConversationRepository {
  Future<List<Conversation>> fetchConversations();

  Future<ConversationThread> fetchThread(String conversationId);
}
