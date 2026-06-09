import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:go_router/go_router.dart';
import 'package:nexus/services/callkit_service.dart';
import 'package:vibration/vibration.dart';

import '../../widgets/class_alert_dialog.dart';


// ── Global keys — import these wherever you need them ──────────────────────
final GlobalKey<NavigatorState>         navigatorKey         = GlobalKey<NavigatorState>();
final ValueNotifier<String?>            pendingRedirectRoute = ValueNotifier(null);

class PushNotificationService {
  static final _fcm               = FirebaseMessaging.instance;
  static final _localNotifications = FlutterLocalNotificationsPlugin();

  static const _channelId   = 'high_importance_channel';
  static const _channelName = 'Main Notifications';

  static const _androidChannel = AndroidNotificationChannel(
    _channelId,
    _channelName,
    description:      'Used for important notifications',
    importance:       Importance.max,
    playSound:        true,
    enableVibration:  true,
    showBadge:        true,
  );

  // ── Main init ─────────────────────────────────────────────────────────────
  static Future<void> init() async {
    await _createNotificationChannel();
    await _initLocalNotifications();
    await _requestPermission();

    await _fcm.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // ── Start CallKit event listener ────────────────────────────────────────
    CallKitService.startListening();

    await _handleTerminatedState();
    _handleBackgroundState();
    _handleForegroundState();

    if (kDebugMode) {
      final token = await _fcm.getToken();
      print('✅ FCM Token: $token');
    }
  }

  // ── Channel creation ──────────────────────────────────────────────────────
  static Future<void> _createNotificationChannel() async {
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation <
    AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(_androidChannel);
      if (kDebugMode) {
        final enabled = await androidPlugin.areNotificationsEnabled();
        print('Notifications enabled: $enabled');
      }
    }
  }

  // ── Local notifications init ──────────────────────────────────────────────
  static Future<void> _initLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit     = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _localNotifications.initialize(
      settings: const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (details) {
        _handleRedirect(details.payload);
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
  }

  // ── Permissions ───────────────────────────────────────────────────────────
  static Future<void> _requestPermission() async {
    final settings = await _fcm.requestPermission(
      alert:  true,
      badge:  true,
      sound:  true,
    );
    if (kDebugMode) {
      print('Permission: ${settings.authorizationStatus}');
    }
  }

  // ── State 1: TERMINATED ───────────────────────────────────────────────────
  static Future<void> _handleTerminatedState() async {
    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      if (kDebugMode) print('Terminated msg: ${initialMessage.data}');

      // Callkit: show incoming call if app was killed
      if (initialMessage.data['type'] == 'incoming_call') {
        await CallKitService.showIncomingCall(initialMessage.data);
      } else {
        pendingRedirectRoute.value = initialMessage.data['route'];
      }
    }
  }

  // ── State 2: BACKGROUND ───────────────────────────────────────────────────
  static void _handleBackgroundState() {
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      if (kDebugMode) print('Background tap: ${message.data}');

      if (message.data['type'] == 'incoming_call') {
        CallKitService.showIncomingCall(message.data);
      } else if (message.data['type'] == 'class_alert') {
        _navigateToClassScreen(message.data['class_id']);
      } else {
        _handleRedirect(message.data['route']);
      }
    });
  }

  // ── State 3: FOREGROUND ───────────────────────────────────────────────────
  static void _handleForegroundState() {
    FirebaseMessaging.onMessage.listen((message) {
      if (kDebugMode) print('Foreground msg: ${message.data}');

      final type = message.data['type'];

      if (type == 'incoming_call') {
        // Show CallKit screen even when app is open
        CallKitService.showIncomingCall(message.data);
        return;
      }

      if (type == 'class_alert') {
        _handleForegroundAlert(message.data);
        return;
      }

      // All other notifications → show as local notification
      _showLocalNotification(message);
    });
  }

  // ── Foreground class alert dialog ─────────────────────────────────────────
  static void _handleForegroundAlert(Map<String, dynamic> data) {
    FlutterRingtonePlayer().playRingtone();
    Vibration.vibrate(pattern: [0, 600, 200, 600]);

    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => ClassAlertDialog(
        subject:   data['subject']   ?? '',
        teacher:   data['teacher']   ?? '',
        startTime: data['start_time'] ?? '',
      ),
    );
  }

  // ── Local notification (foreground, non-call types) ───────────────────────
  static void _showLocalNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    _localNotifications.show(
     id:  message.hashCode,
     title:  notification.title,
     body:  notification.body,
     notificationDetails:  NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Used for important notifications',
          importance:         Importance.max,
          priority:           Priority.high,
          playSound:          true,
          enableVibration:    true,
          icon:               '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: message.data['route'],
    );
  }

  // ── Navigation helpers ────────────────────────────────────────────────────
  static void _navigateToClassScreen(String? classId) {
    if (classId == null) return;
    navigatorKey.currentState?.pushNamed('/class-detail', arguments: classId);
  }

  static void _handleRedirect(String? route) {
    if (route == null || route.isEmpty) return;

    final context = navigatorKey.currentContext;
    if (context != null && context.mounted) {
      GoRouter.of(context).go(route);
    } else {
      pendingRedirectRoute.value = route;
    }
  }

  static Future<String?> getToken() => _fcm.getToken();
}

// ── Top-level background notification tap handler ─────────────────────────
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse details) {
  pendingRedirectRoute.value = details.payload;
}