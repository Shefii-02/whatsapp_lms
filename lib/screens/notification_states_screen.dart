import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../models2/models.dart';
import '../services/alert_service.dart';
import 'student_alert_screen.dart';

// ══════════════════════════════════════════════════════════════════════════════
//  NotificationStatesScreen  –  Screen 3 from design
//  Explains the 3 notification states visually (for demo / onboarding)
//  In production this screen is NOT shown — notifications fire automatically.
// ══════════════════════════════════════════════════════════════════════════════
class NotificationStatesScreen extends StatelessWidget {
  const NotificationStatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C2333),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C2333),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Notification States',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StateCard(
            label: 'APP CLOSED — LOCK SCREEN',
            labelColor: Colors.white70,
            cardColor: const Color(0xFF2A3245),
            child: _LockScreenMockup(),
          ),
          const SizedBox(height: 16),
          _StateCard(
            label: 'APP MINIMISED — HEADS-UP',
            labelColor: Colors.white70,
            cardColor: const Color(0xFF2A3245),
            child: _HeadsUpMockup(),
          ),
          const SizedBox(height: 16),
          _StateCard(
            label: 'APP OPEN — IN-APP BANNER',
            labelColor: Colors.white70,
            cardColor: const Color(0xFF2A3245),
            child: _InAppBannerMockup(),
          ),
          const SizedBox(height: 16),
          _StateCard(
            label: 'ALARM RING TUNE',
            labelColor: Colors.white70,
            cardColor: const Color(0xFF2A3245),
            child: _AlarmExplainer(),
          ),
          const SizedBox(height: 24),

          // ── Demo button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      StudentAlertScreen(alert: SampleData.sampleAlert),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: NexusColors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                '▶  Preview Student Alert Screen',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _StateCard extends StatelessWidget {
  final String label;
  final Color labelColor;
  final Color cardColor;
  final Widget child;
  const _StateCard({
    required this.label,
    required this.labelColor,
    required this.cardColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: labelColor,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Lock Screen Mockup (flutter_callkit_incoming style)
// ──────────────────────────────────────────────────────────────────────────────
class _LockScreenMockup extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Notification card
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: NexusColors.red,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text('📚', style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Nexus',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Spacer(),
                          Text(
                            'now',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2),
                      Text(
                        '🚨 CLASS ALERT — Join NOW!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Mathematics is live! Mr. Rahul is waiting. '
                        'You are marked absent after 5 minutes.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Alarm ringing bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF7B1010),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                '🔔  ALARM RINGING — URGENT',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Action buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: NexusColors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'JOIN CLASS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A3245),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Center(
                      child: Text(
                        'Snooze 5m',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Heads-Up Mockup (awesome_notifications style)
// ──────────────────────────────────────────────────────────────────────────────
class _HeadsUpMockup extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: NexusColors.red,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text('🚨', style: TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Class Alert! Alarm ringing',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: NexusColors.TextDark,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Join Math now — Mr. Rahul (10B)',
                  style: TextStyle(fontSize: 12, color: NexusColors.TextMid),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: NexusColors.red,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'JOIN',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  In-App Banner Mockup
// ──────────────────────────────────────────────────────────────────────────────
class _InAppBannerMockup extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3F3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: NexusColors.red.withOpacity(0.4), width: 1.5),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text('⚠️', style: TextStyle(fontSize: 22)),
              const SizedBox(height: 4),
              Text('🔔', style: TextStyle(fontSize: 18)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'URGENT CLASS ALERT',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: NexusColors.red,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Join Math · Mr. Rahul is live!',
                  style: TextStyle(fontSize: 12, color: NexusColors.TextMid),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: NexusColors.red,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Text(
                  'JOIN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward, color: Colors.white, size: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Alarm Explainer card
// ──────────────────────────────────────────────────────────────────────────────
class _AlarmExplainer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('🎵', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                'Alarm Ring Tune',
                style: TextStyle(
                  color: NexusColors.yellow,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Similar to phone alarm — loud ring tone plays automatically '
            'even if phone is silent. Uses AudioManager.STREAM_ALARM on Android.',
            style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 12),
          _techRow(
            Icons.android,
            'Android',
            'AudioManager.STREAM_ALARM via just_audio + audio_session',
          ),
          const SizedBox(height: 6),
          _techRow(
            Icons.phone_iphone,
            'iOS',
            'AVAudioSession.Category.playback — bypasses silent switch',
          ),
          const SizedBox(height: 6),
          _techRow(
            Icons.notifications_active,
            'Overlay',
            'flutter_callkit_incoming for lock screen full-screen intent',
          ),
        ],
      ),
    );
  }

  Widget _techRow(IconData icon, String platform, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.white54),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$platform: ',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: desc,
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
