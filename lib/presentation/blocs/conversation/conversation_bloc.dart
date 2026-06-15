import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/conversation.dart';
import '../../../domain/repositories/conversation_repository.dart';

import 'conversation_event.dart';
import 'conversation_state.dart';

class ConversationBloc
    extends Bloc<ConversationEvent, ConversationState> {
  final ConversationRepository repository;

  ConversationBloc(this.repository)
      : super(ConversationInitial()) {
    on<LoadConversations>(
      _onLoadConversations,
    );

    on<CreateConversation>(
      _onCreateConversation,
    );

    on<DeleteConversation>(
      _onDeleteConversation,
    );
  }

  Future<void> _onLoadConversations(
    LoadConversations event,
    Emitter<ConversationState> emit,
  ) async {
    emit(ConversationLoading());

    try {
      final conversations =
          await repository.getConversations();

      if (conversations.isEmpty) {
        emit(ConversationEmpty());
      } else {
        emit(
          ConversationLoaded(
            conversations,
          ),
        );
      }
    } catch (e) {
      emit(
        ConversationError(
          e.toString(),
        ),
      );
    }
  }

  Future<void> _onCreateConversation(
    CreateConversation event,
    Emitter<ConversationState> emit,
  ) async {
    try {
      final conversation = Conversation(
        id: const Uuid().v4(),
        title: event.title,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await repository.createConversation(
        conversation,
      );

      add(
        LoadConversations(),
      );
    } catch (e) {
      emit(
        ConversationError(
          e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteConversation(
    DeleteConversation event,
    Emitter<ConversationState> emit,
  ) async {
    try {
      await repository.deleteConversation(
        event.id,
      );

      add(
        LoadConversations(),
      );
    } catch (e) {
      emit(
        ConversationError(
          e.toString(),
        ),
      );
    }
  }
}