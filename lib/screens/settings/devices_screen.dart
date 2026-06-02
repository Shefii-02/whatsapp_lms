import 'package:flutter/material.dart';
import 'simple_settings_page.dart';
class DevicesScreen extends StatelessWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SimpleSettingsPage(
      title: 'Logged Devices',
      children: const [
        ListTile(
          leading: Icon(Icons.phone_android),
          title: Text('Pixel 8 Pro'),
          subtitle: Text('Active now'),
        ),
        ListTile(
          leading: Icon(Icons.laptop_mac),
          title: Text('MacBook Pro'),
          subtitle: Text('Last active 2 hours ago'),
        ),
      ],
    );
  }
}