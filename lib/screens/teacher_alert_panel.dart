import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../models2/models.dart';
import '../services/alert_service.dart';
import 'student_selector_screen.dart';

// ══════════════════════════════════════════════════════════════════════════════
//  TeacherAlertPanel  –  Screen 1 from design
//  "Send Class Alert · Mathematics · Class 10B · 10:00 AM"
// ══════════════════════════════════════════════════════════════════════════════
class TeacherAlertPanel extends StatefulWidget {
  final ClassInfo classInfo;
  const TeacherAlertPanel({super.key, required this.classInfo});

  @override
  State<TeacherAlertPanel> createState() => _TeacherAlertPanelState();
}

class _TeacherAlertPanelState extends State<TeacherAlertPanel> {
  AlertTarget _target = AlertTarget.absentOnly;
  bool _alarmEnabled = true;
  bool _sending = false;

  ClassInfo get c => widget.classInfo;

  int get _targetCount {
    switch (_target) {
      case AlertTarget.absentOnly:
        return c.absent;
      case AlertTarget.allStudents:
        return c.total;
      case AlertTarget.specific:
        return 0; // set by selector
    }
  }

  String get _alertMessage =>
      '⚠️ Class started! Join ${c.subject} now. ${c.teacher} is waiting.';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NexusColors.bg,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AttendanceCard(classInfo: c),
                  const SizedBox(height: 16),
                  _buildSendToSection(),
                  const SizedBox(height: 16),
                  _buildAlarmToggle(),
                  const SizedBox(height: 16),
                  _buildMessagePreview(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          _buildSendButton(context),
        ],
      ),
    );
  }

  // ── Red header ─────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Container(
      color: NexusColors.red,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Row(
                  children: [
                    Icon(Icons.arrow_back, color: Colors.white, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Back to Dashboard',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const Row(
                children: [
                  Text('🚨', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 8),
                  Text(
                    'Send Class Alert',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${c.subject} · ${c.className} · ${c.time}',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── "Send Alert To" section ───────────────────────────────────────────────
  Widget _buildSendToSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('👥', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              'Send Alert To:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: NexusColors.TextDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _TargetOption(
          icon: '👤',
          title: 'Absent Students Only',
          subtitle: '${c.absent} students not joined',
          value: AlertTarget.absentOnly,
          groupValue: _target,
          onChanged: (v) => setState(() => _target = v!),
        ),
        const SizedBox(height: 8),
        _TargetOption(
          icon: '👥',
          icon2: Icons.grid_view,
          title: 'All Students',
          subtitle: 'All ${c.total} students',
          value: AlertTarget.allStudents,
          groupValue: _target,
          onChanged: (v) => setState(() => _target = v!),
        ),
        const SizedBox(height: 8),
        _TargetOption(
          icon: '🎯',
          title: 'Specific Students',
          subtitle: 'Choose from list',
          value: AlertTarget.specific,
          groupValue: _target,
          onChanged: (v) async {
            setState(() => _target = v!);
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StudentSelectorScreen()),
            );
          },
        ),
      ],
    );
  }

  // ── Alarm toggle row ───────────────────────────────────────────────────────
  Widget _buildAlarmToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: NexusColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
      ),
      child: Row(
        children: [
          Text('🔔', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alarm Ring Tone',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: NexusColors.orange,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Like clock alarm — urgent!',
                  style: TextStyle(fontSize: 13, color: NexusColors.TextMid),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.9,
            child: Switch(
              value: _alarmEnabled,
              onChanged: (v) => setState(() => _alarmEnabled = v),
              activeColor: Colors.white,
              activeTrackColor: NexusColors.orange,
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: Colors.grey[300],
            ),
          ),
        ],
      ),
    );
  }

  // ── Message preview ────────────────────────────────────────────────────────
  Widget _buildMessagePreview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: NexusColors.yellowBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📝 Alert Message Preview:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: NexusColors.orange,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '"$_alertMessage"',
            style: TextStyle(
              fontSize: 14,
              color: NexusColors.TextDark,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ── Send button ────────────────────────────────────────────────────────────
  Widget _buildSendButton(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _sending ? null : () => _sendAlert(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: NexusColors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _sending
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('🚨', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Text(
                        'Send Alert Now to $_targetCount Students',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _sendAlert(BuildContext context) async {
    setState(() => _sending = true);
    final alert = ClassAlert(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      subject: c.subject,
      teacher: c.teacher,
      className: c.className,
      time: c.time,
      message: _alertMessage,
      alarmEnabled: _alarmEnabled,
      sentAt: DateTime.now(),
    );
    await NexusAlertService().sendAlert(alert);
    setState(() => _sending = false);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Alert sent to $_targetCount students!'),
          backgroundColor: NexusColors.green,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Attendance card
// ──────────────────────────────────────────────────────────────────────────────
class _AttendanceCard extends StatelessWidget {
  final ClassInfo classInfo;
  const _AttendanceCard({required this.classInfo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: NexusColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: NexusColors.redLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.bar_chart, color: NexusColors.red, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Attendance Status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: NexusColors.TextDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Live class started 5 min ago',
                      style: TextStyle(
                        fontSize: 13,
                        color: NexusColors.TextMid,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _badge(
                '✓ ${classInfo.joined} Joined',
                NexusColors.greenLight,
                NexusColors.green,
                Colors.green.shade700,
              ),
              const SizedBox(width: 8),
              _badge(
                '✗ ${classInfo.absent} Absent',
                NexusColors.redLight,
                NexusColors.red,
                NexusColors.red,
              ),
              const SizedBox(width: 8),
              _badge(
                '${classInfo.total} Total',
                const Color(0xFFF5F5F5),
                Colors.grey.shade400,
                NexusColors.TextMid,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badge(String label, Color bg, Color border, Color text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: text,
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Target option radio card
// ──────────────────────────────────────────────────────────────────────────────
class _TargetOption extends StatelessWidget {
  final String icon;
  final IconData? icon2;
  final String title;
  final String subtitle;
  final AlertTarget value;
  final AlertTarget groupValue;
  final ValueChanged<AlertTarget?> onChanged;

  const _TargetOption({
    required this.icon,
    this.icon2,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  bool get _selected => value == groupValue;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _selected ? NexusColors.redLight : NexusColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _selected ? NexusColors.red : NexusColors.Divider,
            width: _selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(icon, style: TextStyle(fontSize: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _selected ? NexusColors.red : NexusColors.TextDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: NexusColors.TextMid),
                  ),
                ],
              ),
            ),
            Radio<AlertTarget>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged,
              activeColor: NexusColors.red,
            ),
          ],
        ),
      ),
    );
  }
}
