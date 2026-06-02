import 'package:flutter/material.dart';
import '../../theme/app_theme_2.dart';

class SimpleSettingsPage extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const SimpleSettingsPage({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Scaffold(
      backgroundColor: c.bg2,
      appBar: AppBar(
        backgroundColor: c.bg2,
        elevation: 0,
        title: Text(
          title,
          style: TextStyle(
            color: c.text,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: children,
      ),
    );
  }
}