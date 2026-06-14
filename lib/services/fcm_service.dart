// lib/services/fcm_service.dart

import 'dart:io';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../firebase_options.dart';
import '../models/class_alert.dart';
import '../router/app_router.dart'; // ← rootNavigatorKey
import '../screens/student_alert_screen.dart';
import 'alert_service.dart';
import 'api_service.dart';
import 'call_service.dart';
import 'notification_channels.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Background handler — top-level, registered in main() ONLY
// ─────────────────────────────────────────────────────────────────────────────
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // ✅ Background isolate: init channels before showing any notification
  print('🔥 FCM SERVICE HANDLER: ${message.data['type']}');
  await NotificationChannels.init();
  print('✅ Channels initialized');
  await _routeMessage(message, fromBackground: true);
  print('✅ Route message done');
}

// ─────────────────────────────────────────────────────────────────────────────
//  Shared message router
// ─────────────────────────────────────────────────────────────────────────────
Future<void> _routeMessage(
  RemoteMessage message, {
  required bool fromBackground,
}) async {
  final data = message.data;
  final type = data['type'] as String? ?? '';

  switch (type) {
    case 'call':
      await CallService.showIncomingCall(
        callId: data['call_id'] ?? '',
        callerName: data['caller_name'] ?? 'Unknown',
        callerAvatar: data['caller_avatar'],
        isVideo: data['is_video'] == 'true',
      );

    case 'message':
      await _showGenericNotification(message);
    case 'class_alert':
      final alert = ClassAlert(
        id: data['id'] ?? '',
        courseId: int.tryParse(data['id'] ?? '') ?? 0,
        subject: data['subject'] ?? '',
        teacher: data['teacher'] ?? '',
        className: data['class_name'] ?? '',
        time: data['time'] ?? '',
        message: data['message'] ?? '',
        alarmEnabled: data['alarm_enabled'] == 'true',
        sentAt: DateTime.tryParse(data['sent_at'] ?? '') ?? DateTime.now(),
      );

      debugPrint("call coming .................");
      if (fromBackground) {
        debugPrint("call coming .................fromBackground");
        // ✅ Background/killed: only show heads-up notification
        // Cannot navigate or use AlertService (no Flutter UI in background isolate)
        // await AwesomeNotifications().createNotification(
        //   content: NotificationContent(
        //     id:                 alert.id.hashCode.abs() % 2147483647,
        //     channelKey:         'class_alert_channel',
        //     title:              '🚨 ${alert.subject} class starting!',
        //     body:               '${alert.teacher} · ${alert.className} · ${alert.time}',
        //     notificationLayout: NotificationLayout.Default,
        //     category:           NotificationCategory.Call,
        //     criticalAlert:      true,
        //     wakeUpScreen:       true,
        //     fullScreenIntent:   true,
        //     autoDismissible:    false,
        //     color:              const Color(0xFFE24B4A),
        //     payload: {
        //       'type':         'class_alert',
        //       'id':           alert.id,
        //       'subject':      alert.subject,
        //       'teacher':      alert.teacher,
        //       'class_name':   alert.className,
        //       'time':         alert.time,
        //       'message':      alert.message,
        //       'alarm_enabled': alert.alarmEnabled.toString(),
        //       'sent_at':      alert.sentAt.toIso8601String(),
        //     },
        //   ),
        //   actionButtons: [
        //     NotificationActionButton(
        //       key:        'JOIN',
        //       label:      'Join Now',
        //       color:      const Color(0xFFE24B4A),
        //       actionType: ActionType.Default,
        //     ),
        //     NotificationActionButton(
        //       key:        'DISMISS',
        //       label:      'Dismiss',
        //       actionType: ActionType.SilentAction,
        //     ),
        //   ],
        // );

        await AlertService().sendAlert(alert);

      } else {
        debugPrint("call coming .................fromForgound");
        // ✅ Foreground: start alarm + show full screen
        await AlertService().sendAlert(alert);
        // final context = rootNavigatorKey.currentContext;
        // if (context != null && context.mounted) {
        //   Navigator.of(context).push(
        //     MaterialPageRoute(
        //       fullscreenDialog: true,
        //       builder: (_) => StudentAlertScreen(alert: alert),
        //     ),
        //   );
        // }
      }
    // case 'class_alert':
    //   final alert = ClassAlert(
    //     id: data['id'] ?? '',
    //     courseId: int.tryParse(data['id'] ?? '') ?? 0,
    //     subject: data['subject'] ?? '',
    //     teacher: data['teacher'] ?? '',
    //     className: data['class_name'] ?? '',
    //     time: data['time'] ?? '',
    //     message: data['message'] ?? '',
    //     alarmEnabled: data['alarm_enabled'] == 'true',
    //     sentAt: DateTime.tryParse(data['sent_at'] ?? '') ?? DateTime.now(),
    //   );

    // if (fromBackground) {
    //   // Show heads-up notification — AlertService handles audio + awesome_notifications
    //   await AlertService().sendAlert(alert);
    // } else {
    // App is open — show full-screen alert directly
    // await AlertService().sendAlert(alert); // starts alarm audio
    // final context = rootNavigatorKey.currentContext;
    // if (context != null && context.mounted) {
    //   Navigator.of(context).push(
    //     MaterialPageRoute(
    //       fullscreenDialog: true,
    //       builder: (_) => StudentAlertScreen(alert: alert),
    //     ),
    //   );
    // }
    // }
    case 'group_message':
      // ✅ Always show for background; foreground handled by FCMService.init
      //   if (fromBackground)
      await _showChatNotification(message);

    default:
      // if (fromBackground)
      await _showGenericNotification(message);
  }
}

Future<void> _showChatNotification(RemoteMessage message) async {
  final data = message.data;
  final notif = message.notification;
  final title = notif?.title ?? data['title'] ?? 'New message';
  final body = notif?.body ?? data['body'] ?? '';
  final convId = data['conversation_id'] ?? '';
  final avatar = data['sender_avatar'];

  await AwesomeNotifications().createNotification(
    content: NotificationContent(
      id: _stableId(convId),
      channelKey: NotificationChannels.messages,
      title: title,
      body: body,
      notificationLayout: NotificationLayout.Messaging,
      groupKey: convId.isEmpty ? null : 'conv_$convId',
      largeIcon: avatar,
      roundedLargeIcon: true,
      payload: {
        'type': data['type'] ?? 'message',
        'conversation_id': convId,
      },
    ),
    actionButtons: [
      NotificationActionButton(
        key: 'REPLY',
        label: 'Reply',
        actionType: ActionType.SilentBackgroundAction,
        requireInputText: true,
      ),
      NotificationActionButton(
        key: 'MARK_READ',
        label: 'Mark Read',
        actionType: ActionType.SilentBackgroundAction,
      ),
    ],
  );
}

Future<void> _showGenericNotification(RemoteMessage message) async {
  final notif = message.notification;
  if (notif == null) return;
  await AwesomeNotifications().createNotification(
    content: NotificationContent(
      id: _stableId(message.messageId ?? ''),
      channelKey: NotificationChannels.general,
      title: notif.title ?? '',
      body: notif.body ?? '',
      payload: Map<String, String>.from(message.data),
    ),
  );
}

int _stableId(String key) => key.isEmpty
    ? DateTime.now().millisecondsSinceEpoch ~/ 1000
    : key.hashCode.abs() % 2147483647;

// ─────────────────────────────────────────────────────────────────────────────
//  FCMService
// ─────────────────────────────────────────────────────────────────────────────
class FCMService {
  FCMService._();

  static final _fcm = FirebaseMessaging.instance;

  /// Call once after login. Uses rootNavigatorKey from app_router.dart.
  static Future<void> init({required ApiService api}) async {
    await _requestPermission();

    // ✅ Channels already created in background handler if needed;
    //    also init here for foreground / fresh installs
    await NotificationChannels.init();

    await _syncToken(api);
    _fcm.onTokenRefresh.listen((token) => _uploadToken(api, token));

    // ✅ No onBackgroundMessage here — registered in main() only

    // Foreground messages
    FirebaseMessaging.onMessage.listen((msg) async {
      await _routeMessage(msg, fromBackground: false);
    });

    // App opened from background tap
    FirebaseMessaging.onMessageOpenedApp.listen(
      (msg) => _navigateFromNotification(msg.data),
    );

    // App launched from terminated state via tap
    final initial = await _fcm.getInitialMessage();
    if (initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateFromNotification(initial.data);
      });
    }

  }

  // ── Permission ──────────────────────────────────────────────────────────
  static Future<void> _requestPermission() async {
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      announcement: true,
    );
    debugPrint('[FCM] Permission: ${settings.authorizationStatus}');

    if (Platform.isAndroid) {
      // Suppress FCM's own heads-up — awesome_notifications handles display
      await _fcm.setForegroundNotificationPresentationOptions(
        alert: false,
        badge: true,
        sound: false,
      );
    }
  }

  // ── Token ───────────────────────────────────────────────────────────────
  static Future<void> _syncToken(ApiService api) async {
    final token = await _fcm.getToken();
    if (token != null) await _uploadToken(api, token);
  }

  static Future<void> _uploadToken(ApiService api, String token) async {
    try {
      debugPrint('[FCM] Token uploaded');
    } catch (e) {
      debugPrint('[FCM] Token upload failed: $e');
    }
  }

  // ── Navigation ──────────────────────────────────────────────────────────
  // ✅ Uses rootNavigatorKey — single key, no conflicts
  static void _navigateFromNotification(Map<String, dynamic> data) {
    final type = data['type'] as String? ?? '';
    final convId = data['conversation_id'] as String? ?? '';

    switch (type) {
      case 'message':
      case 'group_message':
        if (convId.isNotEmpty) {
          rootNavigatorKey.currentState?.pushNamed('/chat/$convId');
        }
      case 'call':
        break; // CallKit/CallService handles call screen
      default:
        rootNavigatorKey.currentState?.pushNamed('/notifications');
    }
  }

  // ── awesome_notifications action handler ────────────────────────────────
  @pragma('vm:entry-point')
  static Future<void> _onAwesomeAction(ReceivedAction action) async {
    final convId = action.payload?['conversation_id'] ?? '';

    if (action.buttonKeyPressed == 'REPLY') {
      final text = action.buttonKeyInput ?? '';
      if (text.isNotEmpty && convId.isNotEmpty) {
        debugPrint('[FCM] Quick reply to $convId: $text');
        // TODO: inject ApiService and call sendMessage
      }
    } else if (action.buttonKeyPressed == 'MARK_READ') {
      debugPrint('[FCM] Mark read: $convId');
      // TODO: inject ApiService and call mark-read endpoint
    }
  }

  // ── Logout ──────────────────────────────────────────────────────────────
  static Future<void> deleteToken(ApiService api) async {
    final token = await _fcm.getToken();
    if (token == null) return;
    try {
      await _fcm.deleteToken();
      debugPrint('[FCM] Token deleted');
    } catch (e) {
      debugPrint('[FCM] Token delete failed: $e');
    }
  }
}
