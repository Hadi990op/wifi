import 'package:flutter/material.dart';

import '../../../../core/services/mock_mesh_service.dart';

class NearbyScreen extends StatelessWidget {
  final MockMeshService mesh;

  const NearbyScreen({super.key, required this.mesh});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Peers'),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.qr_code_scanner)),
        ],
      ),
      body: StreamBuilder(
        stream: mesh.watchPeers(),
        builder: (context, snapshot) {
          final peers = snapshot.data ?? [];
          return ListView.builder(
            itemCount: peers.length,
            itemBuilder: (context, i) {
              final p = peers[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(child: Text(p.name.substring(0, 1))),
                  title: Text(p.name),
                  subtitle: Text('Hops: ${p.hops} • Signal: ${p.signalStrength}%'),
                  trailing: FilledButton(
                    onPressed: () {},
                    child: const Text('Add'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
