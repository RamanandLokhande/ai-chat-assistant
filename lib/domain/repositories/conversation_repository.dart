import '../entities/conversation.dart';

abstract class ConversationRepository {
  Future<List<Conversation>> getConversations();

  Future<void> createConversation(
    Conversation conversation,
  );

  Future<void> deleteConversation(
    String id,
  );
}