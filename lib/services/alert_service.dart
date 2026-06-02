import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:uuid/uuid.dart';
import '../models2/models.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  NexusAlertService
//
//  Handles all three notification states shown in the design:
//
//  1. LOCK SCREEN / APP CLOSED  → flutter_callkit_incoming full-screen intent
//     Shows the "🚨 CLASS ALERT — Join NOW!" lock-screen card with
//     JOIN CLASS + Snooze 5m actions and 🔔 ALARM RINGING — URGENT banner.
//
//  2. APP MINIMISED — HEADS-UP → awesome_notifications heads-up banner
//     "Class Alert! Alarm ringing · Join Math now — Mr. Rahul (10B)"
//     with a red JOIN action button.
//
//  3. APP OPEN — IN-APP BANNER → fired via a ChangeNotifier that the
//     AlertBanner widget listens to (no OS notification needed).
//
//  4. ALARM AUDIO              → just_audio using AudioSession.alarm
//     Plays even when the phone is in silent/DND mode.
// ─────────────────────────────────────────────────────────────────────────────

class NexusAlertService extends ChangeNotifier {
  static final NexusAlertService _instance = NexusAlertService._();
  factory NexusAlertService() => _instance;
  NexusAlertService._();

  final _audio = AudioPlayer();
  bool _alarmPlaying = false;
  ClassAlert? _activeAlert;
  bool _showInAppBanner = false;

  ClassAlert? get activeAlert     => _activeAlert;
  bool        get showInAppBanner => _showInAppBanner;
  bool        get alarmPlaying    => _alarmPlaying;

  // ── Initialise ─────────────────────────────────────────────────────────────
  Future<void> init() async {
    // awesome_notifications channels
    await AwesomeNotifications().initialize(
      null, // use default icon
      [
        NotificationChannel(
          channelKey: 'class_alert_channel',
          channelName: 'Class Alerts',
          channelDescription: 'Urgent class join alerts from teachers',
          defaultColor: const Color(0xFFD32F2F),
          importance: NotificationImportance.Max,
          channelShowBadge: true,
          criticalAlerts: true,
          playSound: false, // we handle audio ourselves
          enableVibration: true,
          vibrationPattern: highVibrationPattern,
        ),
      ],
      debug: false,
    );

    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onActionReceived,
    );

    // flutter_callkit_incoming events
    FlutterCallkitIncoming.onEvent.listen(_onCallkitEvent);

    // Audio session configured for alarm stream
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration(
      avAudioSessionCategory: AVAudioSessionCategory.playback,
      avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.mixWithOthers,
      avAudioSessionMode: AVAudioSessionMode.defaultMode,
      androidAudioAttributes: AndroidAudioAttributes(
        contentType: AndroidAudioContentType.sonification,
        usage: AndroidAudioUsage.alarm,          // STREAM_ALARM — plays in silent
        flags: AndroidAudioFlags.audibilityEnforced,
      ),
      androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransientMayDuck,
    ));
  }

  // ── Send Alert ─────────────────────────────────────────────────────────────
  Future<void> sendAlert(ClassAlert alert) async {
    _activeAlert = alert;
    _showInAppBanner = true;
    notifyListeners();

    // 1. Full-screen callkit (lock screen + app closed)
    await _showCallkitAlert(alert);

    // 2. Heads-up notification (app minimised)
    await _showHeadsUpNotification(alert);

    // 3. Start alarm audio
    if (alert.alarmEnabled) await _startAlarm();
  }

  // ── Callkit Full-Screen (Lock Screen) ──────────────────────────────────────
  Future<void> _showCallkitAlert(ClassAlert alert) async {
    final uuid = const Uuid().v4();

    final params = CallKitParams(
      id: uuid,
      nameCaller: '🚨 CLASS ALERT — Join NOW!',
      appName: 'Nexus',
      avatar: null,
      handle: '${alert.subject} is live! ${alert.teacher} is waiting.',
      type: 0,                     // 0 = audio call style
      textAccept: 'JOIN CLASS',
      textDecline: 'Snooze 5m',
      duration: 60000,             // auto-dismiss after 60s
      extra: <String, dynamic>{
        'alertId': alert.id,
        'subject': alert.subject,
        'teacher': alert.teacher,
        'className': alert.className,
      },
      headers: <String, dynamic>{},
      android: const AndroidParams(
        isCustomNotification: true,
        isShowLogo: false,
        ringtonePath: 'system_ringtone_default',
        backgroundColor: '#C62828',
        backgroundUrl: null,
        actionColor: '#FFFFFF',
        textColor: '#FFFFFF',
        incomingCallNotificationChannelName: 'Class Alert',
        missedCallNotificationChannelName: 'Missed Class Alert',
        isShowCallID: false,
      ),
      ios: const IOSParams(
        iconName: 'AppIcon',
        handleType: 'generic',
        supportsVideo: false,
        maximumCallGroups: 1,
        maximumCallsPerCallGroup: 1,
        audioSessionMode: 'default',
        audioSessionActive: true,
        audioSessionPreferredSampleRate: 44100.0,
        audioSessionPreferredIOBufferDuration: 0.005,
        supportsDTMF: false,
        supportsHolding: false,
        supportsGrouping: false,
        supportsUngrouping: false,
        ringtonePath: 'system_ringtone_default',
      ),
    );

    await FlutterCallkitIncoming.showCallkitIncoming(params);
  }

  // ── Heads-Up Notification (App Minimised) ─────────────────────────────────
  Future<void> _showHeadsUpNotification(ClassAlert alert) async {
    final allowed = await AwesomeNotifications().isNotificationAllowed();
    if (!allowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }

    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 10,
        channelKey: 'class_alert_channel',
        title: '🚨 Class Alert! Alarm ringing',
        body: 'Join ${alert.subject} now — ${alert.teacher} (${alert.className})',
        notificationLayout: NotificationLayout.Default,
        category: NotificationCategory.Call,
        criticalAlert: true,
        wakeUpScreen: true,
        fullScreenIntent: true,
        autoDismissible: false,
        color: const Color(0xFFD32F2F),
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'JOIN',
          label: 'JOIN',
          color: const Color(0xFFD32F2F),
          actionType: ActionType.Default,
        ),
        NotificationActionButton(
          key: 'SNOOZE',
          label: 'Snooze 5m',
          actionType: ActionType.SilentAction,
        ),
      ],
    );
  }

  // ── Alarm Audio ────────────────────────────────────────────────────────────
  Future<void> _startAlarm() async {
    if (_alarmPlaying) return;
    try {
      // Use a looping alarm tone
      // In production, add assets/sounds/alarm.mp3 to your assets
      await _audio.setAsset('assets/sounds/alarm.mp3');
      await _audio.setLoopMode(LoopMode.one);
      await _audio.play();
      _alarmPlaying = true;
      notifyListeners();
    } catch (_) {
      // Fallback: use system default ringtone path
      try {
        await _audio.setFilePath('/system/media/audio/alarms/Alarm_Buzzer.ogg');
        await _audio.setLoopMode(LoopMode.one);
        await _audio.play();
        _alarmPlaying = true;
        notifyListeners();
      } catch (_) {
        // alarm sound unavailable in this environment – continue silently
      }
    }
  }

  Future<void> stopAlarm() async {
    if (!_alarmPlaying) return;
    await _audio.stop();
    _alarmPlaying = false;
    notifyListeners();
  }

  // ── Dismiss banner ─────────────────────────────────────────────────────────
  void dismissBanner() {
    _showInAppBanner = false;
    notifyListeners();
  }

  // ── Callkit event handler ─────────────────────────────────────────────────
  void _onCallkitEvent(CallEvent? event) {
    if (event == null) return;
    switch (event.event) {
      case Event.actionCallAccept:
        stopAlarm();
        // Navigate to join — handled via navigatorKey in main.dart
        break;
      case Event.actionCallDecline:
        // Snooze: re-schedule after 5 min
        stopAlarm();
        dismissBanner();
        Future.delayed(const Duration(minutes: 5), () {
          if (_activeAlert != null) sendAlert(_activeAlert!);
        });
        break;
      case Event.actionCallEnded:
        stopAlarm();
        dismissBanner();
        break;
      default:
        break;
    }
  }

  // ── awesome_notifications action handler ──────────────────────────────────
  @pragma('vm:entry-point')
  static Future<void> _onActionReceived(ReceivedAction action) async {
    final svc = NexusAlertService();
    if (action.buttonKeyPressed == 'JOIN') {
      await svc.stopAlarm();
      svc.dismissBanner();
    } else if (action.buttonKeyPressed == 'SNOOZE') {
      await svc.stopAlarm();
      svc.dismissBanner();
    }
  }
}
