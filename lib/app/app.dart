import 'package:flutter/material.dart';

import '../core/services/mock_mesh_service.dart';
import '../features/chats/presentation/chats_screen.dart';
import '../features/groups/presentation/groups_screen.dart';
import '../features/mesh/presentation/mesh_screen.dart';
import '../features/nearby/presentation/nearby_screen.dart';
import '../features/settings/presentation/settings_screen.dart';

class MeshChatApp extends StatefulWidget {
  const MeshChatApp({super.key});

  @override
  State<MeshChatApp> createState() => _MeshChatAppState();
}

class _MeshChatAppState extends State<MeshChatApp> {
  final mesh = MockMeshService();
  int index = 0;

  @override
  void dispose() {
    mesh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ChatsScreen(mesh: mesh),
      NearbyScreen(mesh: mesh),
      const GroupsScreen(),
      MeshScreen(mesh: mesh),
      const SettingsScreen(),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MeshChat',
      theme: ThemeData(colorSchemeSeed: Colors.teal, brightness: Brightness.light),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      home: Scaffold(
        body: pages[index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (value) => setState(() => index = value),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.chat_bubble), label: 'Chats'),
            NavigationDestination(icon: Icon(Icons.wifi_tethering), label: 'Nearby'),
            NavigationDestination(icon: Icon(Icons.group), label: 'Groups'),
            NavigationDestination(icon: Icon(Icons.hub), label: 'Mesh'),
            NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
          ],
        ),
      ),
    );
  }
}
