// lib/services/fcm_service.dart


import 'dart:io';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../config/app_config.dart';
import 'api_service.dart';
import 'call_service.dart';
import 'notification_channels.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Top-level background handler — MUST be top-level (not a class method)
// ─────────────────────────────────────────────────────────────────────────────
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await _routeMessage(message, fromBackground: true);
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
        callId:       data['call_id']      ?? '',
        callerName:   data['caller_name']  ?? 'Unknown',
        callerAvatar: data['caller_avatar'],
        isVideo:      data['is_video'] == 'true',
      );

    case 'message':
    case 'group_message':
      if (fromBackground) await _showChatNotification(message);

    default:
      if (message.notification != null && fromBackground) {
        await _showGenericNotification(message);
      }
  }
}

Future<void> _showChatNotification(RemoteMessage message) async {
  final data   = message.data;
  final notif  = message.notification;
  final title  = notif?.title ?? data['title'] ?? 'New message';
  final body   = notif?.body  ?? data['body']  ?? '';
  final convId = data['conversation_id'] ?? '';
  final avatar = data['sender_avatar'];

  await AwesomeNotifications().createNotification(
    content: NotificationContent(
      id:                 _stableId(convId),
      channelKey:         NotificationChannels.messages,
      title:              title,
      body:               body,
      notificationLayout: NotificationLayout.Messaging,
      groupKey:           convId.isEmpty ? null : 'conv_$convId',
      largeIcon:          avatar,
      roundedLargeIcon:   true,
      payload: {
        'type':            data['type'] ?? 'message',
        'conversation_id': convId,
      },
    ),
    actionButtons: [
      NotificationActionButton(
        key:              'REPLY',
        label:            'Reply',
        actionType:       ActionType.SilentBackgroundAction,
        requireInputText: true,
      ),
      NotificationActionButton(
        key:        'MARK_READ',
        label:      'Mark Read',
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
      id:         _stableId(message.messageId ?? ''),
      channelKey: NotificationChannels.general,
      title:      notif.title ?? '',
      body:       notif.body  ?? '',
      payload:    Map<String, String>.from(message.data),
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

  /// Call once from main() after Firebase.initializeApp().
  /// Pass the [ApiService] instance from your provider/locator.
  static Future<void> init({
    required ApiService api,
    required GlobalKey<NavigatorState> navigatorKey,
  }) async {
    // 1. Permission
    await _requestPermission();

    // 2. Notification channels
    await NotificationChannels.init();

    // 3. Get token & upload
    await _syncToken(api);

    // 4. Token refresh listener
    _fcm.onTokenRefresh.listen((token) => _uploadToken(api, token));

    // 5. Background handler (register before any stream subscriptions)
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // 6. Foreground messages
    FirebaseMessaging.onMessage.listen((msg) async {
      await _routeMessage(msg, fromBackground: false);
    });

    // 7. App opened from background notification tap
    FirebaseMessaging.onMessageOpenedApp.listen(
          (msg) => _navigateFromNotification(msg.data, navigatorKey),
    );

    // 8. App launched from terminated state via notification tap
    final initial = await _fcm.getInitialMessage();
    if (initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateFromNotification(initial.data, navigatorKey);
      });
    }

    // 9. awesome_notifications tap/action listener
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onAwesomeAction,
    );
  }

  // ── Permission ──────────────────────────────────────────────────────────────
  static Future<void> _requestPermission() async {
    final settings = await _fcm.requestPermission(
      alert:        true,
      badge:        true,
      sound:        true,
      announcement: true,
    );
    debugPrint('[FCM] Permission: ${settings.authorizationStatus}');

    // On Android: suppress FCM's own heads-up (awesome_notifications handles it)
    if (Platform.isAndroid) {
      await _fcm.setForegroundNotificationPresentationOptions(
        alert: false,
        badge: true,
        sound: false,
      );
    }
  }

  // ── Token upload — uses your real ApiService._dio directly ────────────────
  static Future<void> _syncToken(ApiService api) async {
    final token = await _fcm.getToken();
    if (token != null) await _uploadToken(api, token);
  }

  static Future<void> _uploadToken(ApiService api, String token) async {
    try {
      await api.dio.post(
        "${AppConfig}/api/user/fcm-token",  // e.g. '/api/user/fcm-token'
        data: {
          'fcm_token': token,
          'platform':  Platform.isIOS ? 'ios' : 'android',
        },
      );
      debugPrint('[FCM] Token uploaded');
    } catch (e) {
      debugPrint('[FCM] Token upload failed: $e');
    }
  }

  // ── Navigation on notification tap ─────────────────────────────────────────
  static void _navigateFromNotification(
      Map<String, dynamic> data,
      GlobalKey<NavigatorState> navigatorKey,
      ) {
    final type   = data['type']            as String? ?? '';
    final convId = data['conversation_id'] as String? ?? '';

    switch (type) {
      case 'message':
      case 'group_message':
        if (convId.isNotEmpty) {
          navigatorKey.currentState?.pushNamed('/chat/$convId');
        }
      case 'call':
        break; // CallKit handles call screen
      default:
        navigatorKey.currentState?.pushNamed('/notifications');
    }
  }

  // ── awesome_notifications action handler ────────────────────────────────────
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

  // ── Call on logout ──────────────────────────────────────────────────────────
  static Future<void> deleteToken(ApiService api) async {
    final token = await _fcm.getToken();
    if (token == null) return;
    try {
      await api.dio.delete(
        "${AppConfig}/api/user/fcm-token",
        data: {'fcm_token': token},
      );
      await _fcm.deleteToken();
      debugPrint('[FCM] Token deleted');
    } catch (e) {
      debugPrint('[FCM] Token delete failed: $e');
    }
  }


 }