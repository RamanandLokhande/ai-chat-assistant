import 'package:equatable/equatable.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class LoadMessages extends ChatEvent {
  final String conversationId;

  const LoadMessages(this.conversationId);

  @override
  List<Object?> get props => [conversationId];
}

class SendMessage extends ChatEvent {
  final String conversationId;
  final String content;
  final String baseUrl;
  final String apiKey;
  final String model;

  const SendMessage({
    required this.conversationId,
    required this.content,
    required this.baseUrl,
    required this.apiKey,
    required this.model,
  });

  @override
  List<Object?> get props => [
        conversationId,
        content,
        baseUrl,
        apiKey,
        model,
      ];
}