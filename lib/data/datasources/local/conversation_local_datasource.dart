import 'package:hive/hive.dart';

import '../../models/conversation_model.dart';

abstract class ConversationLocalDataSource {
  Future<List<ConversationModel>>
      getConversations();

  Future<void> addConversation(
    ConversationModel conversation,
  );

  Future<void> deleteConversation(
    String id,
  );
}

class ConversationLocalDataSourceImpl
    implements ConversationLocalDataSource {
  final Box<ConversationModel> conversationBox;

  ConversationLocalDataSourceImpl(
    this.conversationBox,
  );

  @override
  Future<List<ConversationModel>>
      getConversations() async {
    return conversationBox.values.toList();
  }

  @override
  Future<void> addConversation(
    ConversationModel conversation,
  ) async {
    await conversationBox.put(
      conversation.id,
      conversation,
    );
  }

  @override
  Future<void> deleteConversation(
    String id,
  ) async {
    await conversationBox.delete(id);
  }
}