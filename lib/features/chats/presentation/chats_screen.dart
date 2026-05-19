import 'package:flutter/material.dart';

import '../../../chat/presentation/chat_screen.dart';
import '../../../../core/services/mock_mesh_service.dart';

class ChatsScreen extends StatelessWidget {
  final MockMeshService mesh;

  const ChatsScreen({super.key, required this.mesh});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MeshChat')),
      body: StreamBuilder(
        stream: mesh.watchThreads(),
        builder: (context, snapshot) {
          final threads = snapshot.data ?? [];
          if (threads.isEmpty) return const Center(child: Text('No chats yet'));
          return ListView.builder(
            itemCount: threads.length,
            itemBuilder: (context, index) {
              final t = threads[index];
              return ListTile(
                leading: CircleAvatar(child: Text(t.title.substring(0, 1))),
                title: Text(t.title),
                subtitle: Text(t.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: t.unreadCount > 0
                    ? Badge(label: Text('${t.unreadCount}'))
                    : const Icon(Icons.done_all, size: 18),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ChatScreen(thread: t, mesh: mesh),
                  ));
                },
              );
            },
          );
        },
      ),
    );
  }
}
