// lib/screens/student_alert_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../models/class_alert.dart';
import '../services/alert_service.dart';

class StudentAlertScreen extends StatefulWidget {
  final ClassAlert alert;
  const StudentAlertScreen({super.key, required this.alert});

  @override
  State<StudentAlertScreen> createState() => _StudentAlertScreenState();
}

class _StudentAlertScreenState extends State<StudentAlertScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late AnimationController _shakeCtrl;
  late AnimationController _rippleCtrl;
  late Animation<double> _pulseAnim;
  late Animation<double> _shakeAnim;
  late Animation<double> _rippleAnim;
  bool _joining = false;

  // ── App colors ─────────────────────────────────────────────────────────────
  static const _red = Color(0xFFE24B4A);
  static const _redDark = Color(0xFFC0392B);
  static const _redLight = Color(0xFFFFF0F0);
  static const _redFaint = Color(0xFFFFE5E5);
  static const _blue = Color(0xFF2196F3);
  static const _green = Color(0xFF4CAF50);
  static const _textDark = Color(0xFF1A1A2E);
  static const _textMid = Color(0xFF6B7280);
  static const _textLight = Color(0xFF9CA3AF);
  static const _divider = Color(0xFFE5E7EB);
  static const _surface = Color(0xFFF9FAFB);
  static const _white = Colors.white;

  @override
  void initState() {
    super.initState();
    HapticFeedback.vibrate();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.88, end: 1.16).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    )..repeat();

    _shakeAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: -10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.linear));

    _rippleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _rippleAnim = Tween<double>(begin: 0.6, end: 1.4).animate(
      CurvedAnimation(parent: _rippleCtrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _shakeCtrl.dispose();
    _rippleCtrl.dispose();
    super.dispose();
  }

  ClassAlert get a => widget.alert;

  String _minutesAgo() {
    final diff = DateTime.now().difference(a.sentAt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes == 1) return '1 min ago';
    return '${diff.inMinutes} mins ago';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _white,
      body: Column(
        children: [
          _buildUrgentHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  _buildAlarmCard(),
                  const SizedBox(height: 16),
                  _buildJoinButton(),
                  const SizedBox(height: 20),
                  _buildClassDetails(),
                  const SizedBox(height: 8),
                  _buildSentTime(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  // ── Red urgent header ──────────────────────────────────────────────────────
  Widget _buildUrgentHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_redDark, _red],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Shaking bell
                  AnimatedBuilder(
                    animation: _shakeAnim,
                    builder: (_, child) => Transform.rotate(
                      angle: _shakeAnim.value * 0.045,
                      child: child,
                    ),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Text('🔔', style: TextStyle(fontSize: 26)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                '🚨 URGENT',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Class Alert!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          '${a.teacher} · ${a.subject}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Live indicator
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Message bubble
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.25)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '💬',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '"${a.message}"',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          height: 1.45,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Alarm ringing card with ripple ─────────────────────────────────────────
  Widget _buildAlarmCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: _redFaint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _red.withOpacity(0.25), width: 1.5),
      ),
      child: Column(
        children: [
          // Ripple + pulsing clock
          SizedBox(
            width: 120,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Ripple ring
                AnimatedBuilder(
                  animation: _rippleAnim,
                  builder: (_, __) => Transform.scale(
                    scale: _rippleAnim.value,
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _red.withOpacity(
                            (1.4 - _rippleAnim.value).clamp(0.0, 0.5),
                          ),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
                // Second ripple ring (offset phase)
                AnimatedBuilder(
                  animation: _rippleAnim,
                  builder: (_, __) {
                    final v = (_rippleAnim.value + 0.4) % 1.4 + 0.6;
                    return Transform.scale(
                      scale: v.clamp(0.6, 1.4),
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _red.withOpacity(
                              (1.4 - v.clamp(0.6, 1.4)).clamp(0.0, 0.4),
                            ),
                            width: 2,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                // Pulsing alarm emoji
                AnimatedBuilder(
                  animation: _pulseAnim,
                  builder: (_, child) =>
                      Transform.scale(scale: _pulseAnim.value, child: child),
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: _white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _red.withOpacity(0.3),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Text('⏰', style: TextStyle(fontSize: 36)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Alarm is Ringing!',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: _red,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Playing even in silent mode',
            style: TextStyle(
              fontSize: 13,
              color: _red.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 16),
          // Animated sound wave indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(7, (i) {
              return AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, __) {
                  final offset = (i % 3) * 0.15;
                  final v = (_pulseCtrl.value + offset).clamp(0.0, 1.0);
                  final h = 8.0 + (v * 20);
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    width: 4,
                    height: h,
                    decoration: BoxDecoration(
                      color: _red.withOpacity(0.5 + v * 0.5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── Big join button ────────────────────────────────────────────────────────
  Widget _buildJoinButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton(
              onPressed: _joining ? null : _joinClass,
              style: ElevatedButton.styleFrom(
                backgroundColor: _red,
                disabledBackgroundColor: _red.withOpacity(0.6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 6,
                shadowColor: _red.withOpacity(0.45),
              ),
              child: _joining
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('🚀', style: TextStyle(fontSize: 22)),
                        SizedBox(width: 10),
                        Text(
                          'Join Class Now',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap to stop alarm & enter class',
            style: TextStyle(fontSize: 12, color: _textLight),
          ),
        ],
      ),
    );
  }

  // ── Class details card ─────────────────────────────────────────────────────
  Widget _buildClassDetails() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(bottom: BorderSide(color: _divider)),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _redLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Text('📋', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Class Details',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
              ],
            ),
          ),
          // Rows
          _detailRow('📚', 'Subject', a.subject, showDivider: true),
          _detailRow('👨‍🏫', 'Teacher', a.teacher, showDivider: true),
          _detailRow('⏰', 'Time', '${a.time} · Started ${_minutesAgo()}',
              showDivider: true),
          _detailRow('🏫', 'Class', a.className, showDivider: false),
        ],
      ),
    );
  }

  Widget _detailRow(
    String emoji,
    String label,
    String value, {
    required bool showDivider,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 15)),
              const SizedBox(width: 10),
              SizedBox(
                width: 64,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: _textMid,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: _textDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(height: 1, color: _divider, indent: 16, endIndent: 16),
      ],
    );
  }

  Widget _buildSentTime() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Icon(Icons.access_time_rounded, size: 13, color: _textLight),
          const SizedBox(width: 5),
          Text(
            'Alert sent ${_minutesAgo()}',
            style: TextStyle(fontSize: 12, color: _textLight),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: _green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: _green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                const Text(
                  'Class is live',
                  style: TextStyle(
                    fontSize: 11,
                    color: _green,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Bottom actions ─────────────────────────────────────────────────────────
  Widget _buildBottomActions() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: _white,
          border: Border(top: BorderSide(color: _divider)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Dismiss
            Expanded(
              child: OutlinedButton(
                onPressed: _dismiss,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: _divider, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text(
                  'Dismiss',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _textMid,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Join Now
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _joining ? null : _joinClass,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _blue,
                  disabledBackgroundColor: _blue.withOpacity(0.6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  elevation: 4,
                  shadowColor: _blue.withOpacity(0.35),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Join Now',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(Icons.arrow_forward_rounded,
                        color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Actions ────────────────────────────────────────────────────────────────
// in StudentAlertScreen

  Future<void> _joinClass() async {
    debugPrint("JoinClass");
    setState(() => _joining = true);
    HapticFeedback.mediumImpact();
    await AlertService().stopAlarm(); // stops audio + cancels notification
    await Future.delayed(const Duration(milliseconds: 300));
    // if (mounted) {
      context.go(
        '/courses-details',
        extra: {
          'courseId': a.courseId,
          'courseName': a.className,
        },
      );
      // Navigator.pop(context);
    // }
  }

  void _dismiss() async {
    debugPrint("dismissed");
    if (mounted) Navigator.pop(context);
    await AlertService().stopAlarm(); // stops audio + cancels notification
    if (mounted) Navigator.pop(context);
  }

}
