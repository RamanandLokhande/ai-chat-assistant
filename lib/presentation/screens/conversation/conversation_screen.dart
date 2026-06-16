import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../domain/entities/conversation.dart';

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
  final _searchController =
      TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    context
        .read<ConversationBloc>()
        .add(LoadConversations());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Conversation> _filtered(
    List<Conversation> conversations,
  ) {
    if (_searchQuery.isEmpty) {
      return conversations;
    }

    final query = _searchQuery.toLowerCase();
    return conversations
        .where(
          (c) =>
              c.title.toLowerCase().contains(query),
        )
        .toList();
  }

  void _showCreateDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('New Conversation'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText:
                  'Enter conversation title',
            ),
            onSubmitted: (_) {
              _createConversation(
                dialogContext,
                controller.text,
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                _createConversation(
                  dialogContext,
                  controller.text,
                );
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  void _createConversation(
    BuildContext dialogContext,
    String title,
  ) {
    final trimmed = title.trim();
    if (trimmed.isNotEmpty) {
      context.read<ConversationBloc>().add(
            CreateConversation(trimmed),
          );
      Navigator.pop(dialogContext);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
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
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(
              12,
              12,
              12,
              4,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText:
                    'Search conversations...',
                prefixIcon:
                    const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon:
                            const Icon(Icons.clear),
                        onPressed: () {
                          _searchController
                              .clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
              ),
            ),
          ),

          Expanded(
            child: BlocBuilder<ConversationBloc,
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
                  return _buildEmptyState();
                }

                if (state
                    is ConversationLoaded) {
                  final conversations =
                      _filtered(
                    state.conversations,
                  );

                  if (conversations.isEmpty) {
                    return Center(
                      child: Text(
                        'No results for '
                        '"$_searchQuery"',
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .outline,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding:
                        const EdgeInsets.only(
                      top: 8,
                      bottom: 80,
                    ),
                    itemCount:
                        conversations.length,
                    itemBuilder:
                        (context, index) {
                      final conversation =
                          conversations[index];
                      return _buildConversationTile(
                        conversation,
                      );
                    },
                  );
                }

                if (state
                    is ConversationError) {
                  return Center(
                    child: Column(
                      mainAxisSize:
                          MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        Text(state.message),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            context
                                .read<
                                    ConversationBloc>()
                                .add(
                                  LoadConversations(),
                                );
                          },
                          child: const Text(
                            'Retry',
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      floatingActionButton:
          FloatingActionButton(
        onPressed: _showCreateDialog,
        tooltip: 'New Conversation',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.forum_outlined,
            size: 64,
            color:
                Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'No conversations yet',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .outline,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to get started',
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

  Widget _buildConversationTile(
    Conversation conversation,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context)
              .colorScheme
              .primaryContainer,
          child: Text(
            conversation.title.isNotEmpty
                ? conversation.title[0]
                    .toUpperCase()
                : '?',
            style: TextStyle(
              color: Theme.of(context)
                  .colorScheme
                  .onPrimaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          conversation.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          DateFormat('dd MMM yyyy, hh:mm a')
              .format(conversation.updatedAt),
          style: const TextStyle(fontSize: 12),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  BlocProvider.value(
                value:
                    context.read<ChatBloc>(),
                child: ChatScreen(
                  conversationId:
                      conversation.id,
                  conversationTitle:
                      conversation.title,
                ),
              ),
            ),
          );
        },
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Delete',
          onPressed: () {
            _confirmDelete(conversation);
          },
        ),
      ),
    );
  }

  void _confirmDelete(
    Conversation conversation,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Conversation'),
        content: Text(
          'Delete "${conversation.title}"? '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              context
                  .read<ConversationBloc>()
                  .add(
                    DeleteConversation(
                      conversation.id,
                    ),
                  );
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}