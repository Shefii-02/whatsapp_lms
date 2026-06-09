// lib/screens/active_call_screen.dart

import 'dart:async';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import '../services/callkit_service.dart';

class ActiveCallScreen extends StatefulWidget {
  final String callId;
  final Map<String, dynamic> callData;

  const ActiveCallScreen({
    super.key,
    required this.callId,
    required this.callData,
  });

  factory ActiveCallScreen.fromArgs(Object? args) {
    if (args is Map<String, dynamic>) {
      return ActiveCallScreen(
        callId:   args['callId']   as String?               ?? '',
        callData: args['callData'] as Map<String, dynamic>?  ?? {},
      );
    }
    return const ActiveCallScreen(callId: '', callData: {});
  }

  @override
  State<ActiveCallScreen> createState() => _ActiveCallScreenState();
}

class _ActiveCallScreenState extends State<ActiveCallScreen>
    with TickerProviderStateMixin {

  late Timer   _timer;
  int          _seconds    = 0;
  bool         _isMuted    = false;
  bool         _isSpeaker  = true;
  bool         _isSpeaking = true;

  AudioSession? _audioSession;

  late List<AnimationController> _barControllers;
  late List<Animation<double>>   _barAnimations;
  final int _barCount = 5;

  static const _bg        = Color(0xFF0A0E21);
  static const _blue      = Color(0xFF0955FA);
  static const _blueLight = Color(0xFF3B82F6);
  static const _green     = Color(0xFF4ADE80);
  static const _red       = Color(0xFFEF4444);

  @override
  void initState() {
    super.initState();
    _startTimer();
    _initBars();
    // ✅ Audio session first, THEN play audio after it's ready
    _initAudioSessionThenPlay();
  }

  // ── Setup audio focus, then trigger post-accept audio ────────────────────
  Future<void> _initAudioSessionThenPlay() async {
    try {
      _audioSession = await AudioSession.instance;

      await _audioSession!.configure( AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playAndRecord,
        avAudioSessionCategoryOptions:
        AVAudioSessionCategoryOptions.allowBluetooth |
        AVAudioSessionCategoryOptions.defaultToSpeaker,
        avAudioSessionMode: AVAudioSessionMode.voiceChat,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.speech,
          flags:       AndroidAudioFlags.audibilityEnforced,
          usage:       AndroidAudioUsage.voiceCommunication,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: true,
      ));

      await _audioSession!.setActive(true);

      // Default: loudspeaker on
      await _setSpeakerOutput(true);

    } catch (e) {
      debugPrint('AudioSession init error: $e');
    }

    // ✅ Now audio focus is ours — safe to play the accepted audio
    // CallKitService.playAcceptedAudio() has a 400ms internal delay
    // as extra safety, but AudioSession is already ready by now
    CallKitService.playAcceptedAudio();
  }

  // ── Speaker output routing ────────────────────────────────────────────────
  Future<void> _setSpeakerOutput(bool speaker) async {
    if (_audioSession == null) return;
    try {
      await _audioSession!.configure(AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playAndRecord,
        avAudioSessionCategoryOptions: speaker
            ? AVAudioSessionCategoryOptions.defaultToSpeaker |
        AVAudioSessionCategoryOptions.allowBluetooth
            : AVAudioSessionCategoryOptions.allowBluetooth,
        avAudioSessionMode: AVAudioSessionMode.voiceChat,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.speech,
          flags: speaker
              ? AndroidAudioFlags.audibilityEnforced
              : AndroidAudioFlags.none,
          usage: AndroidAudioUsage.voiceCommunication,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
      ));
    } catch (e) {
      debugPrint('setSpeaker error: $e');
    }
  }

  Future<void> _toggleMute() async {
    final muted = !_isMuted;
    setState(() => _isMuted = muted);
    await CallKitService.setMuted(muted);
  }

  Future<void> _toggleSpeaker() async {
    final speaker = !_isSpeaker;
    setState(() => _isSpeaker = speaker);
    await _setSpeakerOutput(speaker);
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
  }

  String get _formattedTime {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _initBars() {
    _barControllers = List.generate(_barCount, (i) {
      return AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 400 + i * 80),
      )..repeat(reverse: true);
    });
    _barAnimations = _barControllers.map((c) {
      return Tween<double>(begin: 6, end: 28).animate(
        CurvedAnimation(parent: c, curve: Curves.easeInOut),
      );
    }).toList();
  }

  Future<void> _endCall() async {
    _timer.cancel();
    for (final c in _barControllers) c.stop();
    await _audioSession?.setActive(false);
    if (widget.callId.isNotEmpty) {
      await CallKitService.endCall(widget.callId);
    } else {
      await CallKitService.endAllCalls();
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _timer.cancel();
    for (final c in _barControllers) c.dispose();
    _audioSession?.setActive(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subject = widget.callData['subject']     ?? 'Class';
    final teacher = widget.callData['caller_name'] ?? 'Teacher';
    final initial = teacher.isNotEmpty ? teacher[0].toUpperCase() : 'T';

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: _bg,
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 36),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: _blue.withOpacity(0.15),
                  border: Border.all(color: _blue.withOpacity(0.35)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('LIVE CLASS',
                    style: TextStyle(
                      color: Color(0xFF5B8FFF),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    )),
              ),
              const SizedBox(height: 18),
              Text(subject,
                  style: const TextStyle(
                    color: Colors.white, fontSize: 22,
                    fontWeight: FontWeight.w500, letterSpacing: 0.5,
                  )),
              const SizedBox(height: 6),
              Text(teacher,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.45), fontSize: 14,
                  )),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.timer_outlined, color: _green, size: 16),
                    const SizedBox(width: 8),
                    Text(_formattedTime,
                        style: const TextStyle(
                          color: _green, fontSize: 20,
                          fontWeight: FontWeight.w500, letterSpacing: 3,
                        )),
                  ],
                ),
              ),
              const SizedBox(height: 44),
              Stack(
                alignment: Alignment.center,
                children: [
                  if (_isSpeaking) ...[
                    _PulseRing(size: 140, opacity: 0.10, color: _blueLight),
                    _PulseRing(size: 116, opacity: 0.18, color: _blueLight),
                  ],
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: _blue,
                    child: Text(initial,
                        style: const TextStyle(
                          fontSize: 32, color: Colors.white,
                          fontWeight: FontWeight.w500,
                        )),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              AnimatedOpacity(
                opacity: _isSpeaking ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(_barCount, (i) {
                    return AnimatedBuilder(
                      animation: _barAnimations[i],
                      builder: (_, __) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 5,
                        height: _barAnimations[i].value,
                        decoration: BoxDecoration(
                          color: _blueLight,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _isSpeaking ? 'Teacher is speaking...' : 'Connected',
                style: TextStyle(
                  color: _isSpeaking ? _blueLight : _green,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // _ControlButton(
                  //   icon:        _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                  //   active:      _isMuted,
                  //   activeColor: _red,
                  //   onTap:       _toggleMute,
                  //   tooltip:     _isMuted ? 'Unmute' : 'Mute',
                  // ),
                  const SizedBox(width: 20),
                  GestureDetector(
                    onTap: _endCall,
                    child: Container(
                      width: 68, height: 68,
                      decoration: const BoxDecoration(
                        color: _red, shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.call_end_rounded,
                          color: Colors.white, size: 28),
                    ),
                  ),
                  const SizedBox(width: 20),
                  // _ControlButton(
                  //   icon:        _isSpeaker ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  //   active:      _isSpeaker,
                  //   activeColor: _blueLight,
                  //   onTap:       _toggleSpeaker,
                  //   tooltip:     _isSpeaker ? 'Switch to earpiece' : 'Switch to speaker',
                  // ),
                ],
              ),
              const SizedBox(height: 16),
              Text('tap  •  to end call',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.2), fontSize: 12,
                  )),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData     iconData;
  final bool         active;
  final Color        activeColor;
  final VoidCallback onTap;
  final String       tooltip;

  const _ControlButton({
    required IconData icon,
    required this.active,
    required this.activeColor,
    required this.onTap,
    required this.tooltip,
  }) : iconData = icon;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color:  active ? activeColor.withOpacity(0.18) : Colors.white.withOpacity(0.08),
            border: Border.all(
              color: active ? activeColor.withOpacity(0.4) : Colors.white.withOpacity(0.15),
            ),
          ),
          child: Icon(iconData,
              color: active ? activeColor : Colors.white.withOpacity(0.7),
              size: 22),
        ),
      ),
    );
  }
}

class _PulseRing extends StatefulWidget {
  final double size, opacity;
  final Color  color;
  const _PulseRing({required this.size, required this.opacity, required this.color});

  @override
  State<_PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<_PulseRing> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.88, end: 1.04).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _anim,
      child: Container(
        width: widget.size, height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color.withOpacity(widget.opacity),
        ),
      ),
    );
  }
}