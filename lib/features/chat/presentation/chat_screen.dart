import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import '../../../core/services/mock_mesh_service.dart';

class ChatScreen extends StatefulWidget {
  final ChatThread thread;
  final MockMeshService mesh;

  const ChatScreen({super.key, required this.thread, required this.mesh});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final messages = widget.mesh.threadMessages(widget.thread.id);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.thread.title),
        actions: const [
          Padding(
            padding: EdgeInsets.all(12),
            child: Icon(Icons.lock_outline, size: 18),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final m = messages[messages.length - 1 - index];
                return Align(
                  alignment:
                      m.isMine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: m.isMine
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(m.body),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Row(
              children: [
                IconButton(onPressed: () {}, icon: const Icon(Icons.attach_file)),
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration:
                        const InputDecoration(hintText: 'Message over mesh...'),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    if (controller.text.trim().isEmpty) return;
                    widget.mesh.sendText(
                      threadId: widget.thread.id,
                      body: controller.text.trim(),
                    );
                    controller.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
