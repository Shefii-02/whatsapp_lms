import 'package:flutter/material.dart';
import 'simple_settings_page.dart';
class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SimpleSettingsPage(
      title: 'My Courses',
      children: const [
        ListTile(
          leading: Icon(Icons.play_circle_outline),
          title: Text('Flutter Masterclass'),
          subtitle: Text('Progress 72%'),
        ),
        ListTile(
          leading: Icon(Icons.play_circle_outline),
          title: Text('Firebase Bootcamp'),
          subtitle: Text('Progress 41%'),
        ),
      ],
    );
  }
}