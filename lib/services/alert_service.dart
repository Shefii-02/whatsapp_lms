// lib/services/alert_service.dart

import 'dart:async';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/class_alert.dart';
import '../router/app_router.dart';
import '../screens/student_alert_screen.dart';
import 'notification_channels.dart';

class AlertService extends ChangeNotifier {
  static final AlertService _instance = AlertService._();
  factory AlertService() => _instance;
  AlertService._();

  final _audio = AudioPlayer();
  bool _alarmPlaying = false;
  ClassAlert? _activeAlert;
  bool _showInAppBanner = false;
  Timer? _snoozeTimer;
  Timer? _pollTimer;

  ClassAlert? get activeAlert => _activeAlert;
  bool get showInAppBanner => _showInAppBanner;
  bool get alarmPlaying => _alarmPlaying;

  static const _notifId = 42;
  static const _stopKey = 'alarm_stop_requested';
  static const _snoozeKey = 'alarm_snooze_requested';
  static const _payloadKey = 'snooze_alert_payload';

  // ── Init ───────────────────────────────────────────────────────────────────
  Future<void> init() async {
    await NotificationChannels.init();
    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: onActionReceived,
    );
    // ✅ Configure audio session for alarm-style playback
    //    gainTransientExclusive: takes focus exclusively, bypasses DND on Android 13+
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration(
      avAudioSessionCategory: AVAudioSessionCategory.playback,
      avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.duckOthers,
      avAudioSessionMode: AVAudioSessionMode.defaultMode,
      androidAudioAttributes: AndroidAudioAttributes(
        contentType: AndroidAudioContentType.sonification,
        usage: AndroidAudioUsage.alarm,
        flags: AndroidAudioFlags.audibilityEnforced,
      ),
      // ✅ gainTransientExclusive prevents Android 13 from stealing focus after 1s
      androidAudioFocusGainType:
          AndroidAudioFocusGainType.gainTransientExclusive,
    ));
    // Handle external audio interruptions (calls, other apps)
    session.interruptionEventStream.listen((event) {
      if (event.begin) {
        // Interrupted — pause but don't stop (will resume after)
        _audio?.pause();
      } else {
        // Interruption ended — resume alarm if it was playing
        if (_alarmPlaying) _audio?.play();
      }
    });

    // Clear any stale flags from previous session
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_stopKey);
    await prefs.remove(_snoozeKey);
    await prefs.remove(_payloadKey);
  }

  // ── Send alert ─────────────────────────────────────────────────────────────
  Future<void> sendAlert(ClassAlert alert) async {
    _snoozeTimer?.cancel();
    _activeAlert = alert;
    _showInAppBanner = true;
    notifyListeners();

    await NotificationChannels.init();
    await _showHeadsUpNotification(alert);

    if (alert.alarmEnabled) await _startAlarm();

    // Push Flutter screen if app is already in foreground
    _navigateToAlertScreen(alert);
  }

  // ── Heads-up notification ──────────────────────────────────────────────────
  Future<void> _showHeadsUpNotification(ClassAlert alert) async {
    await AwesomeNotifications().cancel(_notifId);
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: _notifId,
        channelKey: NotificationChannels.classAlert,
        title: '🔔 CLASS ALERT — Join NOW!',
        body: '${alert.subject} is live! ${alert.teacher} is waiting.'
            ' You are marked absent after 5 minutes.',
        notificationLayout: NotificationLayout.Default,
        category: NotificationCategory.Alarm,
        criticalAlert: true,
        wakeUpScreen: true,
        fullScreenIntent: true,
        autoDismissible: false,
        locked: true,
        color: const Color(0xFFD32F2F),
        payload: {
          'id': alert.id,
          'subject': alert.subject,
          'teacher': alert.teacher,
          'class_name': alert.className,
          'time': alert.time,
          'message': alert.message,
          'alarm_enabled': alert.alarmEnabled.toString(),
          'sent_at': alert.sentAt.toIso8601String(),
        },
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'JOIN',
          label: 'JOIN CLASS',
          color: const Color(0xFF1565C0),
          actionType: ActionType.Default,
        ),
        NotificationActionButton(
          key: 'SNOOZE',
          label: 'Snooze 5m',
          actionType: ActionType.SilentBackgroundAction,
        ),
      ],
    );
  }

  // ── Alarm audio ────────────────────────────────────────────────────────────
  Future<void> _startAlarm() async {
    if (_alarmPlaying) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_stopKey);
    await prefs.remove(_snoozeKey);

    try {
      await _audio.setAsset('assets/sounds/alarm.mp3');
      await _audio.setLoopMode(LoopMode.one);
      await _audio.play();
      _alarmPlaying = true;
      notifyListeners();
    } catch (_) {
      try {
        await _audio.setFilePath('/system/media/audio/alarms/Alarm_Buzzer.ogg');
        await _audio.setLoopMode(LoopMode.one);
        await _audio.play();
        _alarmPlaying = true;
        notifyListeners();
      } catch (_) {}
    }

    _startPolling();
  }

  // ── Poll for cross-isolate stop/snooze signal ──────────────────────────────
  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(milliseconds: 500), (_) async {
      final prefs = await SharedPreferences.getInstance();

      if (prefs.getBool(_stopKey) == true) {
        await prefs.remove(_stopKey);
        _pollTimer?.cancel();
        await _forceStopAudio();
        return;
      }

      if (prefs.getBool(_snoozeKey) == true) {
        await prefs.remove(_snoozeKey);
        _pollTimer?.cancel();
        final alert =
            _activeAlert ?? _alertFromPayload(_payloadMapFromPrefs(prefs));
        await _forceStopAudio();
        if (alert != null) {
          _activeAlert = alert;
          _snoozeTimer = Timer(
            const Duration(minutes: 5),
            () => sendAlert(alert),
          );
        }
        return;
      }
    });
  }

  // ── Force-stop audio unconditionally (no flag checks) ─────────────────────
  // This is the ONLY place that actually touches _audio.stop()
  Future<void> _forceStopAudio() async {
    try {
      await _audio.stop();
    } catch (_) {}
    try {
      await _audio.seek(Duration.zero);
    } catch (_) {}
    try {
      await _audio.setLoopMode(LoopMode.off);
    } catch (_) {}
    _alarmPlaying = false;
    _showInAppBanner = false;
    _pollTimer?.cancel();
    await AwesomeNotifications().cancel(_notifId);
    notifyListeners();
  }

  // ── Public stopAlarm — writes flag AND calls _forceStopAudio ──────────────
  Future<void> stopAlarm() async {
    _snoozeTimer?.cancel();
    _snoozeTimer = null;
    // Write the stop flag so the polling loop (if running in another path)
    // also picks it up
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_stopKey, true);
    // Then force-stop immediately in this isolate too
    await _forceStopAudio();
    _activeAlert = null;
  }

  // ── Snooze ─────────────────────────────────────────────────────────────────
  Future<void> snooze() async {
    final alert = _activeAlert;
    if (alert == null) return;
    _snoozeTimer?.cancel();
    await _forceStopAudio();
    _snoozeTimer = Timer(
      const Duration(minutes: 5),
      () => sendAlert(alert),
    );
  }

  void dismissBanner() {
    _showInAppBanner = false;
    notifyListeners();
  }

  // ── Navigate to StudentAlertScreen ────────────────────────────────────────
  static void _navigateToAlertScreen(ClassAlert alert) {
    final context = rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    // Avoid pushing duplicate screens
    Navigator.of(context).push(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => StudentAlertScreen(alert: alert),
    ));
  }

  // ── Notification action handler ────────────────────────────────────────────
  @pragma('vm:entry-point')
  static Future<void> onActionReceived(ReceivedAction action) async {
    final payload = action.payload ?? {};
    final prefs = await SharedPreferences.getInstance();

    switch (action.buttonKeyPressed) {
      case 'JOIN':
        // ✅ Write stop flag — polling loop kills audio even if it's in
        //    a different call stack / isolate state
        await prefs.setBool(_stopKey, true);
        await AwesomeNotifications().cancel(_notifId);

        // Also stop directly in case polling hasn't ticked yet
        final svc = AlertService();
        await svc._forceStopAudio();
        svc._activeAlert = null;

        // Navigate after the current frame so the app is fully resumed
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final alert =
              AlertService()._activeAlert ?? _alertFromPayload(payload);
          if (alert == null) return;
          final context = rootNavigatorKey.currentContext;
          if (context != null && context.mounted) {
            Navigator.of(context).push(MaterialPageRoute(
              fullscreenDialog: true,
              builder: (_) => StudentAlertScreen(alert: alert),
            ));
          }
        });

      case 'SNOOZE':
        await prefs.setBool(_snoozeKey, true);
        // Persist payload so main isolate can rebuild the alert after 5 min
        await prefs.setString(
          _payloadKey,
          '${payload['id']}|${payload['subject']}|${payload['teacher']}'
          '|${payload['class_name']}|${payload['time']}'
          '|${payload['message']}|${payload['alarm_enabled']}'
          '|${payload['sent_at']}',
        );
        await AwesomeNotifications().cancel(_notifId);

      default:
        // Body tap — open the alert screen
        await prefs.setBool(_stopKey, true);
        await AwesomeNotifications().cancel(_notifId);
        await AlertService()._forceStopAudio();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final alert =
              AlertService()._activeAlert ?? _alertFromPayload(payload);
          if (alert != null) _navigateToAlertScreen(alert);
        });
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  static Map<String, String?> _payloadMapFromPrefs(SharedPreferences prefs) {
    final raw = prefs.getString(_payloadKey) ?? '';
    if (raw.isEmpty) return {};
    final parts = raw.split('|');
    if (parts.length < 8) return {};
    return {
      'id': parts[0],
      'subject': parts[1],
      'teacher': parts[2],
      'class_name': parts[3],
      'time': parts[4],
      'message': parts[5],
      'alarm_enabled': parts[6],
      'sent_at': parts[7],
    };
  }

  static ClassAlert? _alertFromPayload(Map<String, String?>? payload) {
    if (payload == null || (payload['id'] ?? '').isEmpty) return null;
    return ClassAlert(
      id: payload['id'] ?? '',
      courseId: payload['course_id'] as int ?? 0,
      subject: payload['subject'] ?? '',
      teacher: payload['teacher'] ?? '',
      className: payload['class_name'] ?? '',
      time: payload['time'] ?? '',
      message: payload['message'] ?? '',
      alarmEnabled: payload['alarm_enabled'] == 'true',
      sentAt: DateTime.tryParse(payload['sent_at'] ?? '') ?? DateTime.now(),
    );
  }
}
