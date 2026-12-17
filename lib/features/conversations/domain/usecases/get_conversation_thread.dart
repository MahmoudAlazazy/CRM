import '../conversation.dart';
import '../conversation_repository.dart';

/// Reads one thread.
class GetConversationThread {
  const GetConversationThread(this._repository);

  final ConversationRepository _repository;

  Future<ConversationThread> call(String conversationId) =>
      _repository.fetchThread(conversationId);
}
