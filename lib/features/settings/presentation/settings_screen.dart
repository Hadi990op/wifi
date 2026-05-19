import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.person),
            title: Text('Profile'),
            subtitle: Text('Username and avatar'),
          ),
          ListTile(
            leading: Icon(Icons.battery_charging_full),
            title: Text('Battery profile'),
            subtitle: Text('Adaptive scanning'),
          ),
          ListTile(
            leading: Icon(Icons.security),
            title: Text('Security'),
            subtitle: Text('Identity keys and verification'),
          ),
        ],
      ),
    );
  }
}
