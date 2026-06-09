// lib/services/callkit_service.dart

import 'dart:async';
import 'dart:math';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/entities/android_params.dart';
import 'package:flutter_callkit_incoming/entities/call_event.dart';
import 'package:flutter_callkit_incoming/entities/call_kit_params.dart';
import 'package:flutter_callkit_incoming/entities/ios_params.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../config/app_config.dart';
import '../router/app_router.dart';

class CallKitService {
  // ── Audio player only for POST-ACCEPT audio (teacher_waiting_for_you.mp3)
  // Never used during ringing — ringing is handled natively by CallKit
  static final AudioPlayer _audioPlayer = AudioPlayer();

  static String? _currentCallId;
  static Map<String, dynamic>? _currentCallData;
  static Map<String, dynamic>? _pendingNavigationArgs;

  // ── Show incoming call ────────────────────────────────────────────────────
  static Future<void> showIncomingCall(Map<String, dynamic> data) async {
    _currentCallId = data['call_id'] ?? Random().nextInt(999999).toString();
    _currentCallData = data;

    final params = CallKitParams(
      id: _currentCallId!,
      nameCaller: data['caller_name'] ?? 'Teacher',
      appName: AppConfig.appName,
      handle: data['subject'] ?? 'Class Starting',
      avatar: '/assets/icon/app_icon.png',
      type: 0, // 0 = audio, 1 = video
      duration: 30000,
      android: const AndroidParams(
        isCustomNotification: true,
        isShowLogo: false,
        // ─────────────────────────────────────────────────────────────────
        // RINGTONE: place my_ringtone.mp3 in
        //   android/app/src/main/res/raw/my_ringtone.mp3
        // This plays natively — full volume, no audio focus conflict
        // ─────────────────────────────────────────────────────────────────
        // ringtonePath:    'my_ringtone',
        ringtonePath: 'system_ringtone_default',
        backgroundColor: '#0955fa',
        actionColor: '#4CAF50',
      ),
      ios: const IOSParams(iconName: 'Nexus Learning'),
    );

    await FlutterCallkitIncoming.showCallkitIncoming(params);
    // ✅ Do NOT play any just_audio here — let CallKit handle ringing natively
  }

  // ── End helpers ───────────────────────────────────────────────────────────
  static Future<void> endCall(String callId) async {
    await _stopAudio();
    await FlutterCallkitIncoming.endCall(callId);
  }

  static Future<void> endAllCalls() async {
    await _stopAudio();
    await FlutterCallkitIncoming.endAllCalls();
  }

  static Future<void> _stopAudio() async {
    try {
      await _audioPlayer.stop();
    } catch (_) {}
  }

  // ── Mute / unmute post-accept audio ──────────────────────────────────────
  static Future<void> setMuted(bool muted) async {
    try {
      await _audioPlayer.setVolume(muted ? 0.0 : 1.0);
    } catch (e) {
      debugPrint('setMuted error: $e');
    }
  }

  // ── Play post-accept audio ────────────────────────────────────────────────
  // Called AFTER call is accepted and we have audio focus via AudioSession
  // in ActiveCallScreen. Fire-and-forget — does not block navigation.
  static void playAcceptedAudio() {
    () async {
      try {
        // Small delay: let ActiveCallScreen._initAudioSession() finish first
        // so audio focus is properly set before we start playback
        await Future.delayed(const Duration(milliseconds: 400));

        await _audioPlayer.stop();
        await _audioPlayer.setLoopMode(LoopMode.off);
        await _audioPlayer.setVolume(1.0);
        await _audioPlayer
            .setAsset('assets/sounds/teacher_waiting_for_you.mp3');
        await _audioPlayer.play();
        // Audio finishes naturally — no auto end-call, no loop
      } catch (e) {
        debugPrint('playAcceptedAudio error (non-fatal): $e');
      }
    }();
  }

  // ── Navigate via GoRouter ─────────────────────────────────────────────────
  static void _navigateToActiveCall() {
    final args = {
      'callId': _currentCallId ?? '',
      'callData': _currentCallData ?? {},
    };

    final ctx = rootNavigatorKey.currentContext;
    if (ctx != null) {
      debugPrint('✅ Navigating to /active-call');
      ctx.push('/active-call', extra: args);
      return;
    }

    debugPrint('⏳ Context not ready — storing pending navigation');
    _pendingNavigationArgs = args;
  }

  static void flushPendingNavigation(BuildContext context) {
    if (_pendingNavigationArgs == null) return;
    final args = _pendingNavigationArgs!;
    _pendingNavigationArgs = null;
    debugPrint('📲 Flushing pending navigation to /active-call');
    Future.microtask(() => context.push('/active-call', extra: args));
  }

  // ── Event listener ────────────────────────────────────────────────────────
  static bool _isListening = false;

  static void startListening() {
    if (_isListening) return;
    _isListening = true;

    FlutterCallkitIncoming.onEvent.listen(
      (CallEvent? event) async {
        if (event == null) return;

        switch (event) {
          case CallEventActionCallIncoming():
            _currentCallId = event.callKitParams.id;
            debugPrint('📞 Incoming: $_currentCallId');

          case CallEventActionCallAccept():
            _currentCallId = event.id;
            debugPrint('✅ Accepted: $_currentCallId');
            // Navigate first — audio starts inside ActiveCallScreen.initState
            // after AudioSession is configured (see ActiveCallScreen)
            _navigateToActiveCall();

          case CallEventActionCallDecline():
            debugPrint('❌ Declined: ${event.id}');
            await endCall(event.id);

          case CallEventActionCallEnded():
            debugPrint('☎️ Ended: ${event.id}');
            await _stopAudio();

          case CallEventActionCallTimeout():
            debugPrint('⏰ Timeout: ${event.id}');
            await _stopAudio();
            await endAllCalls();

          case CallEventActionCallConnected():
            debugPrint('🔗 Connected: ${event.id}');

          case CallEventActionCallCallback():
            debugPrint('🔁 Callback: ${event.id}');

          case CallEventActionCallStart():
            debugPrint('📤 Start: ${event.id}');

          case CallEventActionCallToggleMute():
            debugPrint('🔇 Mute: ${event.isMuted}');

          case CallEventActionCallToggleHold():
            debugPrint('⏸ Hold: ${event.isOnHold}');

          case CallEventActionCallToggleAudioSession():
            debugPrint('🔊 Audio session: ${event.isActive}');

          case CallEventActionCallToggleDmtf():
            debugPrint('🎹 DTMF: ${event.digits}');

          case CallEventActionCallToggleGroup():
            debugPrint('👥 Group: ${event.callUUIDToGroupWith}');

          case CallEventActionCallCustom():
            debugPrint('⚙️ Custom: ${event.body}');

          case CallEventActionDidUpdateDevicePushTokenVoip():
            debugPrint('🔑 VoIP token updated');
        }
      },
      onError: (e) => debugPrint('CallKit Error: $e'),
    );
  }
}
