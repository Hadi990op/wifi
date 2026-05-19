import 'package:flutter/material.dart';

import '../../../../core/services/mock_mesh_service.dart';

class MeshScreen extends StatelessWidget {
  final MockMeshService mesh;

  const MeshScreen({super.key, required this.mesh});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mesh Health')),
      body: StreamBuilder(
        stream: mesh.watchPeers(),
        builder: (context, snapshot) {
          final peers = snapshot.data ?? [];
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Connected peers: ${peers.length}'),
                const SizedBox(height: 8),
                const Text('Relay mode: ON'),
                const Text('Outbox queue: 0 pending'),
                const Divider(height: 24),
                const Text('Route Overview', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...peers.map((p) => Text('${p.name} via ${p.hops} hop(s)')),
              ],
            ),
          );
        },
      ),
    );
  }
}
