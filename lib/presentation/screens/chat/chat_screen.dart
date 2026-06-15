import 'package:flutter/material.dart';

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
            child: ListView(
              padding:
                  const EdgeInsets.all(12),
              children: const [

                Align(
                  alignment:
                      Alignment.centerRight,
                  child: _UserBubble(
                    text: 'Hello AI',
                  ),
                ),

                SizedBox(height: 10),

                Align(
                  alignment:
                      Alignment.centerLeft,
                  child: _AssistantBubble(
                    text:
                        'Hi! How can I help you today?',
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          Padding(
            padding:
                const EdgeInsets.all(12),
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

                const SizedBox(width: 10),

                IconButton(
                  onPressed: () {

                    if (_controller.text
                        .trim()
                        .isEmpty) {
                      return;
                    }

                    debugPrint(
                      _controller.text,
                    );

                    _controller.clear();
                  },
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

class _UserBubble
    extends StatelessWidget {
  final String text;

  const _UserBubble({
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius:
            BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
        ),
      ),
    );
  }
}

class _AssistantBubble
    extends StatelessWidget {
  final String text;

  const _AssistantBubble({
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius:
            BorderRadius.circular(12),
      ),
      child: Text(text),
    );
  }
}