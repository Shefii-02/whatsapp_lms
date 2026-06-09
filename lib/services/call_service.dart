// lib/services/call_service.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:uuid/uuid.dart';

import 'notification_channels.dart';

typedef CallActionCallback = Future<void> Function(String callId);

class CallService {
  CallService._();

  static CallActionCallback? onAccept;
  static CallActionCallback? onDecline;
  static CallActionCallback? onEnd;

  // ── Show incoming call ─────────────────────────────────────────────────────
  static Future<void> showIncomingCall({
    required String callId,
    required String callerName,
    String? callerAvatar,
    bool isVideo = false,
  }) async {
    // Use the provided callId or generate a stable UUID for CallKit
    final uuid = callId.isEmpty ? const Uuid().v4() : callId;

    final params = CallKitParams(
      id: uuid,
      nameCaller: callerName,
      appName: 'YourApp', // replace with AppConfig.appName
      avatar: callerAvatar,
      handle: callerName,
      type: isVideo ? 1 : 0, // 0 = audio, 1 = video
      duration: 30000, // ring timeout ms
      missedCallNotification: NotificationParams(
        showNotification: true,
        isShowCallback: true,
        subtitle: 'Missed call',
        callbackText: 'Call Back',
      ),
      android: AndroidParams(
        isCustomNotification: true,
        isShowLogo: false,
        ringtonePath: 'system_ringtone_default',
        backgroundColor: '#0A0A0A',
        backgroundUrl: callerAvatar,
        actionColor: '#4CAF50',
        textColor: '#FFFFFF',
        incomingCallNotificationChannelName: 'Incoming Calls',
        missedCallNotificationChannelName: 'Missed Calls',
        isShowCallID: false,
      ),
      ios: IOSParams(
        iconName: 'Nexus Learning', // asset in Runner/Assets.xcassets
        handleType: 'generic',
        supportsVideo: isVideo,
        maximumCallGroups: 1,
        maximumCallsPerCallGroup: 1,
        audioSessionMode: 'default',
        audioSessionActive: true,
        audioSessionPreferredSampleRate: 44100.0,
        audioSessionPreferredIOBufferDuration: 0.005,
        supportsDTMF: true,
        supportsHolding: false,
        supportsGrouping: false,
        supportsUngrouping: false,
        ringtonePath: 'system_ringtone_default',
      ),
    );

    await FlutterCallkitIncoming.showCallkitIncoming(params);
    _listenCallEvents();
  }

  // ── End / reject a call programmatically ──────────────────────────────────
  static Future<void> endCall(String callId) async {
    await FlutterCallkitIncoming.endCall(callId);
  }

  static Future<void> endAllCalls() async {
    await FlutterCallkitIncoming.endAllCalls();
  }

  // ── Event listener ────────────────────────────────────────────────────────
  static bool _listening = false;

  static void _listenCallEvents() {
    if (_listening) return;
    _listening = true;

    FlutterCallkitIncoming.onEvent.listen((event) async {
      if (event == null) return;

      // onEvent(event.event, event.body);
      //
      // final callId = event.body['id'] as String? ?? '';
      //
      // switch (event.event) {
      //   case Event.actionCallAccept:
      //     debugPrint('[CallKit] Accepted: $callId');
      //     await onAccept?.call(callId);
      //
      //   case Event.actionCallDecline:
      //     debugPrint('[CallKit] Declined: $callId');
      //     await onDecline?.call(callId);
      //
      //   case Event.actionCallEnded:
      //     debugPrint('[CallKit] Ended: $callId');
      //     await onEnd?.call(callId);
      //
      //   case Event.actionCallTimeout:
      //     debugPrint('[CallKit] Timeout (missed): $callId');
      // // Missed-call notification shown automatically by the plugin
      //
      //   case Event.actionCallCallback:
      //   // User tapped "Call Back" on the missed-call notification
      //     debugPrint('[CallKit] Callback requested: $callId');
      //
      //   default:
      //     break;
      // }
    });
  }

  /// Register app-level handlers after router + providers are ready.
  ///
  /// Example:
  /// ```dart
  /// CallService.registerHandlers(
  ///   onAccept:  (id) => ref.read(callProvider.notifier).joinCall(id),
  ///   onDecline: (id) => ref.read(callProvider.notifier).rejectCall(id),
  /// );
  /// ```
  static void registerHandlers({
    CallActionCallback? onAccept,
    CallActionCallback? onDecline,
    CallActionCallback? onEnd,
  }) {
    CallService.onAccept = onAccept;
    CallService.onDecline = onDecline;
    CallService.onEnd = onEnd;
  }

  /// Returns any active call from a previous app session (e.g. after restart).
  static Future<dynamic> getActiveCalls() =>
      FlutterCallkitIncoming.activeCalls();
}
