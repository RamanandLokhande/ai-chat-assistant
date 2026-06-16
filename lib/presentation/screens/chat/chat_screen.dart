import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:intl/intl.dart';

import '../../../domain/entities/message.dart';

import '../../blocs/chat/chat_bloc.dart';
import '../../blocs/chat/chat_event.dart';
import '../../blocs/chat/chat_state.dart';
import '../../blocs/settings/settings_bloc.dart';
import '../../blocs/settings/settings_state.dart';

class ChatScreen extends StatefulWidget {
  final String conversationId;
  final String conversationTitle;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.conversationTitle,
  });

  @override
  State<ChatScreen> createState() =>
      _ChatScreenState();
}

class _ChatScreenState
    extends State<ChatScreen> {
  final TextEditingController _controller =
      TextEditingController();
  final ScrollController _scrollController =
      ScrollController();

  @override
  void initState() {
    super.initState();

    context.read<ChatBloc>().add(
          LoadMessages(widget.conversationId),
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance
        .addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController
              .position.maxScrollExtent,
          duration:
              const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage(
    SettingsLoaded settings,
  ) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    context.read<ChatBloc>().add(
          SendMessage(
            conversationId:
                widget.conversationId,
            content: text,
            baseUrl: settings.baseUrl,
            apiKey: settings.apiKey,
            model: settings.model,
          ),
        );

    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.conversationTitle),
      ),
      body: BlocConsumer<ChatBloc, ChatState>(
        listener: (context, state) {
          if (state is ChatLoaded ||
              state is ChatSending) {
            _scrollToBottom();
          }

          if (state is ChatError &&
              state.messages.isNotEmpty) {
            ScaffoldMessenger.of(context)
                .showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                behavior:
                    SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          // Extract messages from whatever state we're in
          final messages = _extractMessages(state);
          final isSending = state is ChatSending;

          return Column(
            children: [
              Expanded(
                child: _buildMessageList(
                  state,
                  messages,
                  isSending,
                ),
              ),
              _buildInputArea(isSending),
            ],
          );
        },
      ),
    );
  }

  List<Message> _extractMessages(
    ChatState state,
  ) {
    if (state is ChatLoaded) {
      return state.messages;
    } else if (state is ChatSending) {
      return state.messages;
    } else if (state is ChatError) {
      return state.messages;
    }
    return [];
  }

  Widget _buildMessageList(
    ChatState state,
    List<Message> messages,
    bool isSending,
  ) {
    if (state is ChatLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (messages.isEmpty &&
        state is! ChatError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 56,
              color: Theme.of(context)
                  .colorScheme
                  .outline,
            ),
            const SizedBox(height: 12),
            Text(
              'No messages yet.\nSay hello!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .outline,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 16,
      ),
      itemCount:
          messages.length + (isSending ? 1 : 0),
      itemBuilder: (context, index) {
        // Typing indicator at the end when sending
        if (isSending &&
            index == messages.length) {
          return _buildTypingIndicator();
        }

        return _buildMessageBubble(
          messages[index],
        );
      },
    );
  }

  Widget _buildMessageBubble(Message message) {
    final isUser = message.role == 'user';
    final colorScheme =
        Theme.of(context).colorScheme;
    final timeStr = DateFormat('hh:mm a')
        .format(message.timestamp);

    return Padding(
      padding:
          const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Align(
            alignment: isUser
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Container(
              constraints: BoxConstraints(
                maxWidth:
                    MediaQuery.of(context)
                            .size
                            .width *
                        0.78,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: isUser
                    ? colorScheme.primary
                    : colorScheme
                        .surfaceContainerHighest,
                borderRadius:
                    BorderRadius.only(
                  topLeft: const Radius.circular(
                    18,
                  ),
                  topRight:
                      const Radius.circular(18),
                  bottomLeft: Radius.circular(
                    isUser ? 18 : 4,
                  ),
                  bottomRight: Radius.circular(
                    isUser ? 4 : 18,
                  ),
                ),
              ),
              child: isUser
                  ? Text(
                      message.content,
                      style: TextStyle(
                        color: colorScheme
                            .onPrimary,
                      ),
                    )
                  : MarkdownBody(
                      data: message.content,
                      styleSheet:
                          MarkdownStyleSheet(
                        p: TextStyle(
                          color: colorScheme
                              .onSurface,
                          fontSize: 15,
                        ),
                        code: TextStyle(
                          backgroundColor:
                              colorScheme
                                  .surfaceContainerHigh,
                          color: colorScheme
                              .onSurface,
                          fontSize: 13,
                        ),
                        codeblockDecoration:
                            BoxDecoration(
                          color: colorScheme
                              .surfaceContainerHigh,
                          borderRadius:
                              BorderRadius.circular(
                            8,
                          ),
                        ),
                      ),
                      selectable: true,
                    ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            timeStr,
            style: TextStyle(
              fontSize: 11,
              color:
                  Theme.of(context)
                      .colorScheme
                      .outline,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest,
            borderRadius:
                const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(4),
              bottomRight:
                  Radius.circular(18),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DotAnimation(delay: 0),
              const SizedBox(width: 4),
              _DotAnimation(delay: 150),
              const SizedBox(width: 4),
              _DotAnimation(delay: 300),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea(bool isSending) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          12,
          8,
          12,
          12,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 4,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: BlocBuilder<SettingsBloc,
            SettingsState>(
          builder: (context, settingsState) {
            final settings =
                settingsState is SettingsLoaded
                    ? settingsState
                    : null;

            return Row(
              crossAxisAlignment:
                  CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: !isSending,
                    maxLines: 4,
                    minLines: 1,
                    textInputAction:
                        TextInputAction.newline,
                    decoration:
                        const InputDecoration(
                      hintText:
                          'Type a message...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: (isSending ||
                          settings == null)
                      ? null
                      : () =>
                          _sendMessage(settings),
                  child: isSending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Animated typing dot
class _DotAnimation extends StatefulWidget {
  final int delay;

  const _DotAnimation({required this.delay});

  @override
  State<_DotAnimation> createState() =>
      _DotAnimationState();
}

class _DotAnimationState
    extends State<_DotAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration:
          const Duration(milliseconds: 600),
    );

    _animation = Tween<double>(
      begin: 0,
      end: -6,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    Future.delayed(
      Duration(milliseconds: widget.delay),
      () {
        if (mounted) {
          _controller.repeat(reverse: true);
        }
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: child,
        );
      },
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .outline,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}