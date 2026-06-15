import 'package:hive/hive.dart';

import '../../models/message_model.dart';

abstract class MessageLocalDataSource {
  Future<List<MessageModel>> getMessages(
    String conversationId,
  );

  Future<void> addMessage(
    MessageModel message,
  );
}

class MessageLocalDataSourceImpl
    implements MessageLocalDataSource {

  final Box<MessageModel>
      messageBox;

  MessageLocalDataSourceImpl(
    this.messageBox,
  );

  @override
  Future<List<MessageModel>>
      getMessages(
    String conversationId,
  ) async {

    return messageBox.values
        .where(
          (message) =>
              message.conversationId ==
              conversationId,
        )
        .toList();
  }

  @override
  Future<void> addMessage(
    MessageModel message,
  ) async {

    await messageBox.put(
      message.id,
      message,
    );
  }
}