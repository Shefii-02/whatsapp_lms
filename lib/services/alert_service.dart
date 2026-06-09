// lib/services/alert_service.dart
//
//  Changes from original:
//    + listenToBridge() — connects AlertServiceBridge (static FCM context)
//      to this ChangeNotifier so foreground FCM class_alert triggers the
//      in-app overlay / alarm automatically.

import 'dart:typed_data';

import 'package:audio_session/audio_session.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../models/class_alert.dart';
import 'push_notification_service.dart';   // for AlertServiceBridge

class AlertService extends ChangeNotifier {
  static final AlertService _instance = AlertService._();
  factory AlertService() => _instance;
  AlertService._();

  final _audio = AudioPlayer();
  bool       _alarmPlaying    = false;
  ClassAlert? _activeAlert;
  bool       _showInAppBanner = false;

  ClassAlert? get activeAlert     => _activeAlert;
  bool        get showInAppBanner => _showInAppBanner;
  bool        get alarmPlaying    => _alarmPlaying;

  // ── Connect to the FCM foreground bridge ──────────────────────────────────
  // Call once from main() after AlertService is constructed.
  void listenToBridge() {
    AlertServiceBridge.instance.addListener(_onBridgeAlert);
  }

  void _onBridgeAlert(ClassAlert alert) {
    // Foreground FCM class_alert arrives here → trigger full in-app alarm
    sendAlert(alert);
  }

  @override
  void dispose() {
    AlertServiceBridge.instance.removeListener(_onBridgeAlert);
    _audio.dispose();
    super.dispose();
  }

  // ── Initialise (audio session) ────────────────────────────────────────────
  Future<void> init() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration(
      avAudioSessionCategory: AVAudioSessionCategory.playback,
      avAudioSessionCategoryOptions:
      AVAudioSessionCategoryOptions.mixWithOthers,
      avAudioSessionMode: AVAudioSessionMode.defaultMode,
      androidAudioAttributes: AndroidAudioAttributes(
        contentType: AndroidAudioContentType.sonification,
        usage:       AndroidAudioUsage.alarm,   // STREAM_ALARM — plays in silent
        flags:       AndroidAudioFlags.audibilityEnforced,
      ),
      androidAudioFocusGainType:
      AndroidAudioFocusGainType.gainTransientMayDuck,
    ));
  }

  // ── Send Alert (called both directly and via bridge) ──────────────────────
  Future<void> sendAlert(ClassAlert alert) async {
    _activeAlert    = alert;
    _showInAppBanner = true;
    notifyListeners();

    if (alert.alarmEnabled) await _startAlarm();
  }

  // ── Alarm Audio ────────────────────────────────────────────────────────────
  Future<void> _startAlarm() async {
    if (_alarmPlaying) return;
    try {
      await _audio.setAsset('assets/sounds/alarm.mp3');
      await _audio.setLoopMode(LoopMode.one);
      await _audio.play();
      _alarmPlaying = true;
      notifyListeners();
    } catch (_) {
      try {
        await _audio.setFilePath(
            '/system/media/audio/alarms/Alarm_Buzzer.ogg');
        await _audio.setLoopMode(LoopMode.one);
        await _audio.play();
        _alarmPlaying = true;
        notifyListeners();
      } catch (_) {
        // alarm sound unavailable — continue silently
      }
    }
  }

  Future<void> stopAlarm() async {
    if (!_alarmPlaying) return;
    await _audio.stop();
    _alarmPlaying = false;
    notifyListeners();
  }

  void dismissBanner() {
    _showInAppBanner = false;
    notifyListeners();
  }

  // ── awesome_notifications action handler ──────────────────────────────────
  @pragma('vm:entry-point')
  static Future<void> onActionReceived(ReceivedAction action) async {
    final svc = AlertService();
    if (action.buttonKeyPressed == 'JOIN' ||
        action.buttonKeyPressed == 'DISMISS') {
      await svc.stopAlarm();
      svc.dismissBanner();
    }
  }
}