import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

abstract class NotificationChannels {
  static const messages = 'messages_channel';
  static const calls = 'calls_channel';
  static const general = 'general_channel';
  static const updates = 'updates_channel';
  static const classAlert = 'class_alert_channel';
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    await AwesomeNotifications().initialize(
      null,
      [
        NotificationChannel(
          channelKey: messages,
          channelName: 'Messages',
          channelDescription: 'Chat messages and group notifications',
          importance: NotificationImportance.High,
          defaultPrivacy: NotificationPrivacy.Private,
          defaultRingtoneType: DefaultRingtoneType.Notification,
          enableVibration: true,
          enableLights: true,
          ledColor: Colors.green,
          channelShowBadge: true,
          playSound: true,
        ),
        NotificationChannel(
          channelKey: calls,
          channelName: 'Calls',
          channelDescription: 'Incoming voice and video calls',
          importance: NotificationImportance.Max,
          defaultPrivacy: NotificationPrivacy.Public,
          defaultRingtoneType: DefaultRingtoneType.Ringtone,
          enableVibration: true,
          locked: true,
          channelShowBadge: false,
          playSound: true,
        ),
        NotificationChannel(
          channelKey: general,
          channelName: 'General',
          channelDescription: 'App alerts and system notifications',
          importance: NotificationImportance.Default,
          defaultPrivacy: NotificationPrivacy.Private,
          channelShowBadge: true,
          playSound: true,
        ),
        NotificationChannel(
          channelKey: updates,
          channelName: 'Updates',
          channelDescription: 'Class schedules, payments and announcements',
          importance: NotificationImportance.Default,
          defaultPrivacy: NotificationPrivacy.Private,
          channelShowBadge: true,
          playSound: true,
        ),
        // ✅ THIS was missing
        NotificationChannel(
          channelKey: classAlert,
          channelName: 'Class Alerts',
          channelDescription: 'Urgent class join alerts from teachers',
          importance: NotificationImportance.Max,
          defaultPrivacy: NotificationPrivacy.Public,
          defaultRingtoneType: DefaultRingtoneType.Alarm,
          defaultColor: const Color(0xFF7CCD9E),
          enableVibration: true,
          criticalAlerts: true,
          channelShowBadge: true,
          playSound: false, // AlertService handles audio directly
        ),
      ],
      debug: true,
    );

    final allowed = await AwesomeNotifications().isNotificationAllowed();
    if (!allowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }
  }
  static void reset() => _initialized = false;
}
