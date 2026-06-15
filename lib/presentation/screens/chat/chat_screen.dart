import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/chat/chat_bloc.dart';
import '../../blocs/chat/chat_event.dart';
import '../../blocs/chat/chat_state.dart';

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
  final TextEditingController
      _controller =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    context.read<ChatBloc>().add(
      LoadMessages(
        widget.conversationId,
      ),
    );
  }

  void _sendMessage() {
    if (_controller.text
        .trim()
        .isEmpty) {
      return;
    }

    context.read<ChatBloc>().add(
      SendMessage(
        conversationId:
            widget.conversationId,
        content:
            _controller.text.trim(),
      ),
    );

    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.conversationTitle,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<
                ChatBloc,
                ChatState>(
              builder:
                  (context, state) {
                if (state
                    is ChatLoading) {
                  return const Center(
                    child:
                        CircularProgressIndicator(),
                  );
                }

                if (state
                    is ChatLoaded) {
                  return ListView.builder(
                    padding:
                        const EdgeInsets.all(
                      12,
                    ),
                    itemCount:
                        state
                            .messages
                            .length,
                    itemBuilder:
                        (
                          context,
                          index,
                        ) {
                      final message =
                          state.messages[
                              index];

                      final isUser =
                          message.role ==
                              'user';

                      return Padding(
                        padding:
                            const EdgeInsets.only(
                          bottom: 10,
                        ),
                        child: Align(
                          alignment: isUser
                              ? Alignment
                                  .centerRight
                              : Alignment
                                  .centerLeft,
                          child: Container(
                            padding:
                                const EdgeInsets.all(
                              12,
                            ),
                            decoration:
                                BoxDecoration(
                              color: isUser
                                  ? Colors.blue
                                  : Colors
                                      .grey
                                      .shade300,
                              borderRadius:
                                  BorderRadius.circular(
                                12,
                              ),
                            ),
                            child: Text(
                              message.content,
                              style:
                                  TextStyle(
                                color: isUser
                                    ? Colors
                                        .white
                                    : Colors
                                        .black,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }

                if (state
                    is ChatError) {
                  return Center(
                    child: Text(
                      state.message,
                    ),
                  );
                }

                return const SizedBox();
              },
            ),
          ),

          const Divider(),

          Padding(
            padding:
                const EdgeInsets.all(
              12,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller:
                        _controller,
                    decoration:
                        const InputDecoration(
                      hintText:
                          'Type a message...',
                      border:
                          OutlineInputBorder(),
                    ),
                    maxLines: null,
                  ),
                ),

                const SizedBox(
                  width: 10,
                ),

                IconButton(
                  onPressed:
                      _sendMessage,
                  icon: const Icon(
                    Icons.send,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}