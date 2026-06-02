import 'package:dummy_app/screens/student_alert_screen.dart';
import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../models2/models.dart';

// ══════════════════════════════════════════════════════════════════════════════
//  StudentSelectorScreen  –  Screen 2 from design
//  Multi-select · Absent first · Search
// ══════════════════════════════════════════════════════════════════════════════
class StudentSelectorScreen extends StatefulWidget {
  const StudentSelectorScreen({super.key});

  @override
  State<StudentSelectorScreen> createState() => _StudentSelectorScreenState();
}

class _StudentSelectorScreenState extends State<StudentSelectorScreen> {
  final Set<String> _selected = {};
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    // Pre-select absent students
    for (final s in SampleData.students) {
      if (s.status == StudentStatus.absent) _selected.add(s.id);
    }
    _searchCtrl.addListener(
      () => setState(() => _query = _searchCtrl.text.toLowerCase()),
    );
  }

  final demoAlert = ClassAlert(
    message: 'Class has started. Join immediately!',
    subject: 'Mathematics',
    teacher: 'Mr. Rahul',
    time: '10:00 AM',
    className: 'Grade 10 - A',
    sentAt: DateTime.now(), id: '001', alarmEnabled: true,
  );

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Student> get _absent => SampleData.students
      .where(
        (s) =>
            s.status == StudentStatus.absent &&
            (_query.isEmpty ||
                s.name.toLowerCase().contains(_query) ||
                s.rollNo.toLowerCase().contains(_query)),
      )
      .toList();

  List<Student> get _present => SampleData.students
      .where(
        (s) =>
            s.status == StudentStatus.present &&
            (_query.isEmpty ||
                s.name.toLowerCase().contains(_query) ||
                s.rollNo.toLowerCase().contains(_query)),
      )
      .toList();

  int get _selectedCount => _selected.length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NexusColors.bg,
      body: Column(
        children: [
          _buildHeader(context),
          _buildSearchBar(),
          _buildSubtitle(),
          Expanded(child: _buildList()),
          _buildSendButton(context),
        ],
      ),
    );
  }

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
                      'Back',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const Row(
                children: [
                  Text('🎯', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 8),
                  Text(
                    'Select Students',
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
                'Tap to select · Multi-select enabled',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: NexusColors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Icon(Icons.search, color: NexusColors.TextLight, size: 20),
            ),
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                style: TextStyle(fontSize: 15, color: NexusColors.TextDark),
                decoration: InputDecoration(
                  hintText: 'Search student name...',
                  hintStyle: TextStyle(
                    color: NexusColors.TextLight,
                    fontSize: 15,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
            if (_query.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _searchCtrl.clear();
                  setState(() => _query = '');
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(
                    Icons.close,
                    color: NexusColors.TextLight,
                    size: 18,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    final absentCount = SampleData.students
        .where((s) => s.status == StudentStatus.absent)
        .length;
    return Container(
      color: NexusColors.white,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Text(
        'Absent students shown first · $absentCount not joined',
        style: TextStyle(fontSize: 13, color: NexusColors.TextMid),
      ),
    );
  }

  Widget _buildList() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        if (_absent.isNotEmpty) ...[
          _sectionHeader(
            'NOT JOINED (${_absent.length})',
            NexusColors.redLight,
            NexusColors.red,
          ),
          ..._absent.map(
            (s) => _StudentTile(
              student: s,
              selected: _selected.contains(s.id),
              onTap: () => setState(() {
                if (_selected.contains(s.id))
                  _selected.remove(s.id);
                else
                  _selected.add(s.id);
              }),
            ),
          ),
        ],
        if (_present.isNotEmpty) ...[
          _sectionHeader(
            'JOINED (${_present.length})',
            NexusColors.greenLight,
            NexusColors.green,
          ),
          ..._present.map(
            (s) => _StudentTile(
              student: s,
              selected: _selected.contains(s.id),
              onTap: () => setState(() {
                if (_selected.contains(s.id))
                  _selected.remove(s.id);
                else
                  _selected.add(s.id);
              }),
            ),
          ),
        ],
      ],
    );
  }

  Widget _sectionHeader(String label, Color bg, Color color) {
    return Container(
      color: bg,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSendButton(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _selectedCount == 0
                ? null
                : () =>
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StudentAlertScreen(
                      alert: demoAlert,
                    ),
                  ),
                ),
            style: ElevatedButton.styleFrom(
              backgroundColor: NexusColors.red,
              disabledBackgroundColor: Colors.grey.shade300,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Send Alert to $_selectedCount Selected',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Text('🚨', style: TextStyle(fontSize: 18)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Student Tile
// ──────────────────────────────────────────────────────────────────────────────
class _StudentTile extends StatelessWidget {
  final Student student;
  final bool selected;
  final VoidCallback onTap;
  const _StudentTile({
    required this.student,
    required this.selected,
    required this.onTap,
  });

  Color get _avatarColor {
    // Consistent color per student based on initials
    final colors = [
      const Color(0xFF7E57C2),
      const Color(0xFF42A5F5),
      const Color(0xFF26A69A),
      const Color(0xFFEC407A),
      const Color(0xFF66BB6A),
      const Color(0xFFFFA726),
    ];
    return colors[student.name.codeUnitAt(0) % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final isAbsent = student.status == StudentStatus.absent;
    return InkWell(
      onTap: onTap,
      child: Container(
        color: selected
            ? (isAbsent ? const Color(0xFFFFF3F3) : const Color(0xFFF0FFF0))
            : Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Checkbox
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: selected ? NexusColors.red : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: selected ? NexusColors.red : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: selected
                  ? Icon(Icons.check, color: Colors.white, size: 14)
                  : null,
            ),
            const SizedBox(width: 12),
            // Avatar
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _avatarColor,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                student.initials,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Name + roll
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: NexusColors.TextDark,
                    ),
                  ),
                  Text(
                    student.rollNo,
                    style: TextStyle(fontSize: 13, color: NexusColors.TextMid),
                  ),
                ],
              ),
            ),
            // Status badge
            if (isAbsent)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: NexusColors.redLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Absent',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: NexusColors.red,
                  ),
                ),
              )
            else
              Text(
                'Present ✓',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: NexusColors.green,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
