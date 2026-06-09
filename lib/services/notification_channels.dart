// lib/services/notification_channels.dart

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

abstract class NotificationChannels {
  // Channel keys — reference these everywhere
  static const messages = 'messages_channel';
  static const calls    = 'calls_channel';
  static const general  = 'general_channel';
  static const updates  = 'updates_channel';

  static Future<void> init() async {
    await AwesomeNotifications().initialize(
      // null = use app launcher icon; or pass 'resource://drawable/notif_icon'
      null,
      [
        // ── Chat messages ──────────────────────────────────────────────────
        NotificationChannel(
          channelKey:         messages,
          channelName:        'Messages',
          channelDescription: 'Chat messages and group notifications',
          importance:         NotificationImportance.High,
          defaultPrivacy:     NotificationPrivacy.Private,
          defaultRingtoneType: DefaultRingtoneType.Notification,
          enableVibration:    true,
          enableLights:       true,
          ledColor:           Colors.green,
          channelShowBadge:   true,
          playSound:          true,
        ),

        // ── Incoming calls ─────────────────────────────────────────────────
        // (CallKit handles the UI; this channel is for fallback on Android)
        NotificationChannel(
          channelKey:         calls,
          channelName:        'Calls',
          channelDescription: 'Incoming voice and video calls',
          importance:         NotificationImportance.Max,
          defaultPrivacy:     NotificationPrivacy.Public,
          defaultRingtoneType: DefaultRingtoneType.Ringtone,
          enableVibration:    true,
          locked:             true,   // user cannot dismiss until answered
          channelShowBadge:   false,
          playSound:          true,
        ),

        // ── General / system ───────────────────────────────────────────────
        NotificationChannel(
          channelKey:         general,
          channelName:        'General',
          channelDescription: 'App alerts and system notifications',
          importance:         NotificationImportance.Default,
          defaultPrivacy:     NotificationPrivacy.Private,
          channelShowBadge:   true,
          playSound:          true,
        ),

        // ── Course / payment updates ───────────────────────────────────────
        NotificationChannel(
          channelKey:         updates,
          channelName:        'Updates',
          channelDescription: 'Class schedules, payments and announcements',
          importance:         NotificationImportance.Default,
          defaultPrivacy:     NotificationPrivacy.Private,
          channelShowBadge:   true,
          playSound:          true,
        ),
      ],
      // Show debug logs in development
      debug: true,
    );
  }
}