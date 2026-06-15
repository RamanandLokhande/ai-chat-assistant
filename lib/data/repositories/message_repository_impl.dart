import '../../domain/entities/message.dart';
import '../../domain/repositories/message_repository.dart';

import '../datasources/local/message_local_datasource.dart';
import '../models/message_model.dart';

class MessageRepositoryImpl
    implements MessageRepository {
  final MessageLocalDataSource
      localDataSource;

  MessageRepositoryImpl(
    this.localDataSource,
  );

  @override
  Future<List<Message>> getMessages(
    String conversationId,
  ) async {
    final messages =
        await localDataSource
            .getMessages(
      conversationId,
    );

    return messages
        .map(
          (message) => Message(
            id: message.id,
            conversationId:
                message.conversationId,
            role: message.role,
            content: message.content,
            timestamp:
                message.timestamp,
          ),
        )
        .toList();
  }

  @override
  Future<void> addMessage(
    Message message,
  ) async {
    await localDataSource.addMessage(
      MessageModel(
        id: message.id,
        conversationId:
            message.conversationId,
        role: message.role,
        content: message.content,
        timestamp:
            message.timestamp,
      ),
    );
  }
}