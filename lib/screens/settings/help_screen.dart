import 'package:flutter/material.dart';
import 'simple_settings_page.dart';
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SimpleSettingsPage(
      title: 'Help',
      children: const [
        ListTile(
          leading: Icon(Icons.article_outlined),
          title: Text('FAQ'),
        ),
        ListTile(
          leading: Icon(Icons.support_agent),
          title: Text('Contact Support'),
        ),
        ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('App Info'),
        ),
      ],
    );
  }
}