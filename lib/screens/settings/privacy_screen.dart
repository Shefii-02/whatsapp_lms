import 'simple_settings_page.dart';
import 'package:flutter/material.dart';



class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SimpleSettingsPage(
      title: 'Privacy',
      children: const [
        SwitchListTile(
          value: true,
          onChanged: null,
          title: Text('Last Seen'),
        ),
        SwitchListTile(
          value: true,
          onChanged: null,
          title: Text('Profile Photo'),
        ),
        SwitchListTile(
          value: false,
          onChanged: null,
          title: Text('Read Receipts'),
        ),
      ],
    );
  }
}