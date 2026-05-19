import 'package:flutter/material.dart';

class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Groups')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: Icon(Icons.group_add),
            title: Text('Create group'),
            subtitle: Text('Create a local mesh group without internet'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.groups_2),
            title: Text('Rescue Ops'),
            subtitle: Text('12 members • encrypted'),
          ),
        ],
      ),
    );
  }
}
