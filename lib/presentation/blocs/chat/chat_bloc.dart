import 'package:flutter_bloc/flutter_bloc.dart';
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
    on<LoadMessages>(_onLoadMessages);
    on<SendMessage>(_onSendMessage);
  }

  Future<void> _onLoadMessages(
    LoadMessages event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading());

    try {
      final messages = await repository.getMessages(
        event.conversationId,
      );

      // Sort messages by timestamp so history is always chronological
      messages.sort(
        (a, b) => a.timestamp.compareTo(b.timestamp),
      );

      emit(ChatLoaded(messages));
    } catch (e) {
      emit(ChatError(message: e.toString()));
    }
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<ChatState> emit,
  ) async {
    // Get current messages to maintain history
    final currentMessages = state is ChatLoaded
        ? (state as ChatLoaded).messages
        : state is ChatSending
            ? (state as ChatSending).messages
            : <Message>[];

    // Save user message to local storage
    final userMessage = Message(
      id: const Uuid().v4(),
      conversationId: event.conversationId,
      role: 'user',
      content: event.content,
      timestamp: DateTime.now(),
    );

    await repository.addMessage(userMessage);

    final updatedMessages = [
      ...currentMessages,
      userMessage,
    ];

    // Show typing indicator while waiting for AI
    emit(ChatSending(updatedMessages));

    try {
      // Build message history for context-aware responses
      final history = updatedMessages
          .map(
            (msg) => {
              'role': msg.role,
              'content': msg.content,
            },
          )
          .toList();

      final aiResponse = await aiService.sendMessage(
        baseUrl: event.baseUrl,
        apiKey: event.apiKey,
        model: event.model,
        messages: history,
      );

      final assistantMessage = Message(
        id: const Uuid().v4(),
        conversationId: event.conversationId,
        role: 'assistant',
        content: aiResponse,
        timestamp: DateTime.now(),
      );

      await repository.addMessage(assistantMessage);

      emit(
        ChatLoaded([
          ...updatedMessages,
          assistantMessage,
        ]),
      );
    } catch (e) {
      // Show error but keep existing messages visible
      emit(
        ChatError(
          message: e.toString().replaceFirst('Exception: ', ''),
          messages: updatedMessages,
        ),
      );
    }
  }
}