import '../../domain/entities/conversation.dart';
import '../../domain/repositories/conversation_repository.dart';

import '../datasources/local/conversation_local_datasource.dart';
import '../models/conversation_model.dart';

class ConversationRepositoryImpl
    implements ConversationRepository {

  final ConversationLocalDataSource
      localDataSource;

  ConversationRepositoryImpl(
    this.localDataSource,
  );

  @override
  Future<List<Conversation>>
      getConversations() async {

    final conversations =
        await localDataSource
            .getConversations();

    return conversations
        .map(
          (conversation) =>
              Conversation(
                id: conversation.id,
                title: conversation.title,
                createdAt:
                    conversation.createdAt,
                updatedAt:
                    conversation.updatedAt,
              ),
        )
        .toList();
  }

  @override
  Future<void> createConversation(
    Conversation conversation,
  ) async {

    final model =
        ConversationModel(
          id: conversation.id,
          title: conversation.title,
          createdAt:
              conversation.createdAt,
          updatedAt:
              conversation.updatedAt,
        );

    await localDataSource
        .addConversation(model);
  }

  @override
  Future<void> deleteConversation(
    String id,
  ) async {

    await localDataSource
        .deleteConversation(id);
  }
}