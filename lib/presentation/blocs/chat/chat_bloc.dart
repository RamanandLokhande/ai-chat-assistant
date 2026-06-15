import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/message.dart';
import '../../../domain/repositories/message_repository.dart';

import '../../../data/datasources/remote/ai_remote_datasource.dart';

import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final MessageRepository repository;
  final AIRemoteDataSource aiService;

  ChatBloc(
    this.repository,
    this.aiService,
  ) : super(ChatInitial()) {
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
      // User Message
      final userMessage = Message(
        id: const Uuid().v4(),
        conversationId:
            event.conversationId,
        role: 'user',
        content: event.content,
        timestamp: DateTime.now(),
      );

      await repository.addMessage(
        userMessage,
      );

      // AI Response
      final aiResponse =
          await aiService.sendMessage(
        baseUrl:
            dotenv.env[
                'OPENROUTER_BASE_URL']!,
        apiKey:
            dotenv.env[
                'OPENROUTER_API_KEY']!,
        model:
            dotenv.env[
                'OPENROUTER_MODEL']!,
        prompt: event.content,
      );

      // Assistant Message
      final assistantMessage =
          Message(
        id: const Uuid().v4(),
        conversationId:
            event.conversationId,
        role: 'assistant',
        content: aiResponse,
        timestamp: DateTime.now(),
      );

      await repository.addMessage(
        assistantMessage,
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