import '../conversation.dart';
import '../conversation_repository.dart';

/// Reads the inbox list.
class GetConversations {
  const GetConversations(this._repository);

  final ConversationRepository _repository;

  Future<List<Conversation>> call() => _repository.fetchConversations();
}
