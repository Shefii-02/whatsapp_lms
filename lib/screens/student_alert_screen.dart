import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models2/models.dart';
import '../theme/theme.dart';
import '../models/models.dart';
import '../services/alert_service.dart';

// ══════════════════════════════════════════════════════════════════════════════
//  StudentAlertScreen  –  Screen 4 from design
//  "Urgent Alert! · Alarm is Ringing · Join Class Now · Class Details"
//  This is the FULL-SCREEN in-app overlay that appears when:
//    - The student has the app open and receives an alert
//    - The student taps the callkit / notification to open the app
// ══════════════════════════════════════════════════════════════════════════════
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
  late Animation<double> _pulseAnim;
  late Animation<double> _shakeAnim;
  bool _joining = false;

  @override
  void initState() {
    super.initState();

    // Vibrate on open
    HapticFeedback.vibrate();

    // Pulsing alarm bell
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(
      begin: 0.9,
      end: 1.15,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    // Shake animation for the bell
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..repeat();
    _shakeAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.linear));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  ClassAlert get a => widget.alert;

  String _minutesAgo() {
    final diff = DateTime.now().difference(a.sentAt);
    if (diff.inMinutes < 1) return 'Just now';
    return '${diff.inMinutes}min ago';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NexusColors.white,
      body: Column(
        children: [
          // ── Red urgent header
          _buildUrgentHeader(),
          // ── Alarm card
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildAlarmCard(),
                  _buildJoinButton(context),
                  const SizedBox(height: 20),
                  _buildClassDetails(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          // ── Bottom dismiss / join actions
          _buildBottomActions(context),
        ],
      ),
    );
  }

  // ── Red banner at top ─────────────────────────────────────────────────────
  Widget _buildUrgentHeader() {
    return Container(
      color: NexusColors.red,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Animated bell
                  AnimatedBuilder(
                    animation: _shakeAnim,
                    builder: (_, child) => Transform.rotate(
                      angle: _shakeAnim.value * 0.05,
                      child: child,
                    ),
                    child: Text('🔔', style: TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Urgent Alert!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'From Mr. Rahul · Mathematics',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '"${a.message}"',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.5,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Alarm ringing card ────────────────────────────────────────────────────
  Widget _buildAlarmCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: NexusColors.redLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NexusColors.red.withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        children: [
          // Pulsing alarm clock emoji
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, child) =>
                Transform.scale(scale: _pulseAnim.value, child: child),
            child: Text('⏰', style: TextStyle(fontSize: 54)),
          ),
          const SizedBox(height: 12),
          Text(
            'Alarm is Ringing!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: NexusColors.red,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Loud ring tone playing\neven in silent mode',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: NexusColors.TextMid,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ── Big Join button ───────────────────────────────────────────────────────
  Widget _buildJoinButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _joining ? null : () => _joinClass(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: NexusColors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 4,
                shadowColor: NexusColors.red.withOpacity(0.4),
              ),
              child: _joining
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('🚀', style: TextStyle(fontSize: 20)),
                        SizedBox(width: 10),
                        Text(
                          'Join Class Now',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap to stop alarm & join',
            style: TextStyle(fontSize: 12, color: NexusColors.TextLight),
          ),
        ],
      ),
    );
  }

  // ── Class details card ────────────────────────────────────────────────────
  Widget _buildClassDetails() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: NexusColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NexusColors.Divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Class Details',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: NexusColors.TextDark,
            ),
          ),
          const SizedBox(height: 14),
          _detailRow('📚', 'Subject', a.subject),
          Divider(height: 20, color: NexusColors.Divider),
          _detailRow('👨‍🏫', 'Teacher', a.teacher),
          Divider(height: 20, color: NexusColors.Divider),
          _detailRow('⏰', 'Time', '${a.time} (Started ${_minutesAgo()})'),
          Divider(height: 20, color: NexusColors.Divider),
          _detailRow('🏫', 'Class', a.className),
        ],
      ),
    );
  }

  Widget _detailRow(String emoji, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        SizedBox(
          width: 72,
          child: Text(
            '$label:',
            style: TextStyle(
              fontSize: 14,
              color: NexusColors.TextMid,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: NexusColors.TextDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ── Bottom action row (Dismiss + Join Now) ────────────────────────────────
  Widget _buildBottomActions(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: NexusColors.white,
          border: Border(top: BorderSide(color: NexusColors.Divider)),
        ),
        child: Row(
          children: [
            // Dismiss
            Expanded(
              child: OutlinedButton(
                onPressed: () => _dismiss(context),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: NexusColors.Divider, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  'Dismiss',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: NexusColors.TextMid,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Join Now
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _joining ? null : () => _joinClass(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: NexusColors.blueBright,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 3,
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
                    Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _joinClass(BuildContext context) async {
    setState(() => _joining = true);
    HapticFeedback.mediumImpact();
    await NexusAlertService().stopAlarm();
    await Future.delayed(const Duration(milliseconds: 600));
    if (context.mounted) {
      // In real app: navigate to class/meeting screen
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Joining Mathematics class…'),
          backgroundColor: NexusColors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  void _dismiss(BuildContext context) {
    NexusAlertService().stopAlarm();
    NexusAlertService().dismissBanner();
    Navigator.pop(context);
  }
}
