import 'package:flutter/material.dart';

class ChatScreen extends StatelessWidget {
  final String conversationId;
  final String conversationTitle;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.conversationTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          conversationTitle,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: ListTile(
                title: Text(
                  conversationTitle,
                ),
                subtitle: Text(
                  'Conversation ID: $conversationId',
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Expanded(
              child: Center(
                child: Text(
                  'Messages will be implemented on Day 2',
                  textAlign:
                      TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                  ),
                ),
              ),
            ),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    enabled: false,
                    decoration:
                        const InputDecoration(
                      hintText:
                          'Message input coming tomorrow...',
                      border:
                          OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                IconButton(
                  onPressed: null,
                  icon: Icon(Icons.send),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}