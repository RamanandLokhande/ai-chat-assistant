import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/message.dart';
import '../../../domain/repositories/message_repository.dart';

import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final MessageRepository repository;

  ChatBloc(this.repository)
      : super(ChatInitial()) {
    on<LoadMessages>(
      _onLoadMessages,
    );

    on<SendMessage>(
      _onSendMessage,
    );
  }

  Future<void> _onLoadMessages(
    LoadMessages event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading());

    try {
      final messages =
          await repository.getMessages(
        event.conversationId,
      );

      emit(
        ChatLoaded(
          messages,
        ),
      );
    } catch (e) {
      emit(
        ChatError(
          e.toString(),
        ),
      );
    }
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<ChatState> emit,
  ) async {
    try {
      final message = Message(
        id: const Uuid().v4(),
        conversationId:
            event.conversationId,
        role: 'user',
        content: event.content,
        timestamp: DateTime.now(),
      );

      await repository.addMessage(
        message,
      );

      add(
        LoadMessages(
          event.conversationId,
        ),
      );
    } catch (e) {
      emit(
        ChatError(
          e.toString(),
        ),
      );
    }
  }
}
