import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../blocs/conversation/conversation_bloc.dart';
import '../../blocs/conversation/conversation_event.dart';
import '../../blocs/conversation/conversation_state.dart';

import '../../blocs/chat/chat_bloc.dart';

import '../chat/chat_screen.dart';
import '../settings/settings_screen.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});

  @override
  State<ConversationScreen> createState() =>
      _ConversationScreenState();
}

class _ConversationScreenState
    extends State<ConversationScreen> {
  @override
  void initState() {
    super.initState();

    context.read<ConversationBloc>().add(
      LoadConversations(),
    );
  }

  void _showCreateDialog() {
    final controller =
        TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'New Conversation',
          ),
          content: TextField(
            controller: controller,
            decoration:
                const InputDecoration(
              hintText:
                  'Enter conversation title',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Cancel',
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text
                    .trim()
                    .isNotEmpty) {
                  context
                      .read<ConversationBloc>()
                      .add(
                        CreateConversation(
                          controller.text
                              .trim(),
                        ),
                      );

                  Navigator.pop(
                    context,
                  );
                }
              },
              child: const Text(
                'Create',
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Conversations',
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.settings,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<
          ConversationBloc,
          ConversationState>(
        builder: (context, state) {
          if (state
              is ConversationLoading) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          if (state
              is ConversationEmpty) {
            return const Center(
              child: Text(
                'No Conversations Yet',
              ),
            );
          }

          if (state
              is ConversationLoaded) {
            return ListView.builder(
              itemCount:
                  state.conversations.length,
              itemBuilder:
                  (context, index) {
                final conversation =
                    state.conversations[index];

                return Card(
                  margin:
                      const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    title: Text(
                      conversation.title,
                    ),
                    subtitle: Text(
                      DateFormat(
                        'dd MMM yyyy, hh:mm a',
                      ).format(
                        conversation
                            .updatedAt,
                      ),
                    ),

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (
                            context,
                          ) =>
                              BlocProvider.value(
                            value: context
                                .read<
                                    ChatBloc>(),
                            child:
                                ChatScreen(
                              conversationId:
                                  conversation
                                      .id,
                              conversationTitle:
                                  conversation
                                      .title,
                            ),
                          ),
                        ),
                      );
                    },

                    trailing:
                        IconButton(
                      icon: const Icon(
                        Icons.delete,
                      ),
                      onPressed: () {
                        context
                            .read<
                                ConversationBloc>()
                            .add(
                              DeleteConversation(
                                conversation.id,
                              ),
                            );
                      },
                    ),
                  ),
                );
              },
            );
          }

          if (state
              is ConversationError) {
            return Center(
              child: Text(
                state.message,
              ),
            );
          }

          return const SizedBox();
        },
      ),
      floatingActionButton:
          FloatingActionButton(
        onPressed: _showCreateDialog,
        child: const Icon(
          Icons.add,
        ),
      ),
    );
  }
}