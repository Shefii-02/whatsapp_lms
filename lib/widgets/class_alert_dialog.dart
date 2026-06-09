import 'package:flutter/material.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';

class ClassAlertDialog extends StatefulWidget {
  final String subject, teacher, startTime;
  const ClassAlertDialog({super.key,
    required this.subject,
    required this.teacher,
    required this.startTime,
  });

  @override
  State<ClassAlertDialog> createState() => _ClassAlertDialogState();
}

class _ClassAlertDialogState extends State<ClassAlertDialog> {
  @override
  void dispose() {
    FlutterRingtonePlayer().stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(children: [
        Icon(Icons.alarm, color: Colors.orange, size: 28),
        SizedBox(width: 8),
        Text('Class in 5 minutes!'),
      ]),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(widget.subject,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Text('Teacher: ${widget.teacher}'),
        Text('Time: ${widget.startTime}'),
      ]),
      actions: [
        TextButton(
          onPressed: () {
            FlutterRingtonePlayer().stop();
            Navigator.pop(context);
          },
          child: Text('Dismiss'),
        ),
        ElevatedButton(
          onPressed: () {
            FlutterRingtonePlayer().stop();
            Navigator.pop(context);
            // Navigate to class screen
          },
          child: Text('Go to class'),
        ),
      ],
    );
  }
}