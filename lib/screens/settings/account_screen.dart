import 'package:flutter/material.dart';
import 'simple_settings_page.dart';
import '../../theme/app_theme_2.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return SimpleSettingsPage(
      title: 'Account',
      children: [
        ListTile(
          leading: Icon(Icons.phone, color: c.green),
          title: const Text('Change Number'),
          subtitle: const Text('Update your phone number'),
        ),

        ListTile(
          leading: Icon(Icons.email_outlined, color: c.green),
          title: const Text('Email Address'),
          subtitle: const Text('vincent@example.com'),
        ),

        ListTile(
          leading: Icon(Icons.delete_outline, color: Colors.red),
          title: const Text('Delete Account'),
        ),
      ],
    );
  }
}