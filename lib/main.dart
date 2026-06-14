// lib/main.dart

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexus/services/alert_service.dart';
import 'package:nexus/services/notification_channels.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'firebase_options.dart';
import 'router/app_router.dart'; // ← rootNavigatorKey lives HERE only
import 'theme/app_theme.dart';
import 'providers/theme_provider.dart';
import 'services/sync_service.dart';
import 'services/callkit_service.dart';
import 'services/push_notification_service.dart';
import '../services/fcm_service.dart';

// ── Only scaffoldMessengerKey lives here now ───────────────────────────────
// rootNavigatorKey is defined in app_router.dart — do NOT redefine it here
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

// ── Background FCM handler — must be top-level ────────────────────────────
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('🔥 BACKGROUND HANDLER FIRED: ${message.data}'); // ← add this

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  print('🔔 Background handler fired: ${message.data}');

  AwesomeNotifications().setListeners(
    onActionReceivedMethod: NotificationController.onActionReceivedMethod,
  );

  final type = message.data['type'];

  if (type == 'incoming_call') {
    await CallKitService.showIncomingCall(message.data);
    return;
  }

  //
  // if (type == 'class_alert') {
  //   await showClassAlertNotification(message.data);  // ← your new function
  //   return;
  // }
}

// ── Entry point ────────────────────────────────────────────────────────────
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await PushNotificationService.init();

  WidgetsBinding.instance.addObserver(
    AppLifecycleHandler(),
  );

  runApp(const ProviderScope(child: MyApp()));
}

// ── Root widget ────────────────────────────────────────────────────────────
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(syncServiceProvider);

    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: AppTheme.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      scaffoldMessengerKey: scaffoldMessengerKey,
    );
  }
}

// In your background handler (_firebaseMessagingBackgroundHandler)
// and foreground handler

Future<void> showClassAlertNotification(Map<String, dynamic> data) async {
  final localNotif = FlutterLocalNotificationsPlugin();

  await localNotif.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );

  AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'class_alert_channel',
    'Class Alerts',
    channelDescription: 'Urgent class start alerts',
    importance: Importance.max,
    priority: Priority.max,
    fullScreenIntent: true, // ← THIS makes it full-screen like CallKit
    category: AndroidNotificationCategory.call, // ← call style UI
    autoCancel: false,
    ongoing: true, // ← stays until dismissed
    playSound: true,
    sound: RawResourceAndroidNotificationSound('alert'),
    enableVibration: true,
    vibrationPattern: Int64List.fromList([0, 500, 200, 500]),
    actions: [
      // ← buttons on notification
      AndroidNotificationAction(
        'dismiss',
        'Dismiss',
        cancelNotification: true,
      ),
      AndroidNotificationAction(
        'join',
        'Join Now',
        cancelNotification: true,
        showsUserInterface: true, // ← opens app on tap
      ),
    ],
  );

  await localNotif.show(
    id: data['alert_id'].hashCode,
    title: '🔔 ${data['subject']} class starting!',
    body: data['message'] ?? 'Tap to join now',
    notificationDetails: NotificationDetails(android: androidDetails),
    // Pass data so app knows which alert to show
    payload: jsonEncode(data),
  );
}

class NotificationController {
  @pragma('vm:entry-point')
  static Future<void> onActionReceivedMethod(
    ReceivedAction action,
  ) async {
    switch (action.buttonKeyPressed) {
      case 'JOIN':
        print('JOIN pressed');

        // Stop alarm
        await AlertService().stopAlarm();

        // Open class screen
        // Navigate using your router
        break;

      case 'SNOOZE':
        print('SNOOZE pressed');

        await AlertService().stopAlarm();

        // Schedule again after 5 minutes
        await AlertService().snooze();

        break;

      default:
        print('Notification tapped');
    }
  }
}

class AppLifecycleHandler extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AlertService().stopAlarm();
    }
  }
}
