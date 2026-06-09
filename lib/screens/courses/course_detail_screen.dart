// lib/screens/courses/course_detail_screen.dart

import 'package:flutter/material.dart' hide MaterialType;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/course_models.dart';
import '../../theme/app_theme.dart';
import 'courses_screen.dart';
import 'material_viewer_screen.dart';

// ── Provider ──────────────────────────────────────────────────────────────────

final courseDetailProvider =
    FutureProvider.family<CourseDetail, int>((ref, id) {
  return ref.watch(courseServiceProvider).getCourseDetail(id);
});

// ── Screen ────────────────────────────────────────────────────────────────────

class CourseDetailScreen extends ConsumerStatefulWidget {
  final int courseId;
  final String courseName;

  const CourseDetailScreen({
    super.key,
    required this.courseId,
    required this.courseName,
  });

  @override
  ConsumerState<CourseDetailScreen> createState() =>
      _CourseDetailScreenState();
}

class _CourseDetailScreenState extends ConsumerState<CourseDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c      = AppColors.of(context);
    final detail = ref.watch(courseDetailProvider(widget.courseId));

    return Scaffold(
      backgroundColor: c.bg,
      body: detail.when(
        loading: () => Scaffold(
          backgroundColor: c.bg,
          appBar: AppBar(
              backgroundColor: c.bg2,
              title: Text(widget.courseName,
                  style: TextStyle(color: c.text, fontWeight: FontWeight.w700)),
              leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: c.text),
                  onPressed: () => Navigator.pop(context))),
          body: const Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Scaffold(
          backgroundColor: c.bg,
          appBar: AppBar(
              backgroundColor: c.bg2,
              leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: c.text),
                  onPressed: () => Navigator.pop(context))),
          body: Center(
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(e.toString(), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                      onPressed: () =>
                          ref.invalidate(courseDetailProvider(widget.courseId)),
                      child: const Text('Retry')),
                ]),
          ),
        ),
        data: (detail) => _DetailBody(
          detail: detail,
          tabs: _tabs,
          c: c,
        ),
      ),
    );
  }
}

// ── Detail body ───────────────────────────────────────────────────────────────

class _DetailBody extends StatelessWidget {
  final CourseDetail detail;
  final TabController tabs;
  final AppColors c;

  const _DetailBody(
      {required this.detail, required this.tabs, required this.c});

  @override
  Widget build(BuildContext context) {
    final course = detail.course;

    return NestedScrollView(
      headerSliverBuilder: (ctx, _) => [
        SliverAppBar(
          backgroundColor: c.bg2,
          pinned: true,
          expandedHeight: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: c.text),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(course.name,
              style: TextStyle(
                  color: c.text,
                  fontWeight: FontWeight.w700,
                  fontSize: 17),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          bottom: TabBar(
            controller: tabs,
            indicatorColor: c.green,
            indicatorWeight: 2.5,
            labelColor: c.green,
            unselectedLabelColor: c.text3,
            labelStyle:
                const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            tabs: const [
              Tab(text: 'Classes'),
              Tab(text: 'Materials'),
            ],
          ),
        ),

        // ── Info strip (no image) ──────────────────────────────────────────
        SliverToBoxAdapter(
          child: _InfoStrip(course: course, c: c),
        ),
      ],
      body: TabBarView(
        controller: tabs,
        children: [
          _ClassesTab(detail: detail, c: c),
          _MaterialsTab(materials: detail.materials, c: c),
        ],
      ),
    );
  }
}

// ── Info strip ────────────────────────────────────────────────────────────────

class _InfoStrip extends StatelessWidget {
  final Course course;
  final AppColors c;
  const _InfoStrip({required this.course, required this.c});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: c.bg2,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Description
          if (course.description != null &&
              course.description!.isNotEmpty) ...[
            Text(course.description!,
                style: TextStyle(
                    fontSize: 13, color: c.text2, height: 1.5)),
            const SizedBox(height: 12),
          ],

          // Stats chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (course.teacherName != null)
                _InfoChip(
                    icon: Icons.person_outline,
                    label: course.teacherName!,
                    c: c),
              _InfoChip(
                  icon: Icons.video_library_outlined,
                  label:
                      '${course.completedClasses ?? 0}/${course.totalClasses ?? 0} classes',
                  c: c),
              if (course.expiresAt != null)
                _InfoChip(
                    icon: Icons.calendar_today_outlined,
                    label:
                        'Until ${DateFormat("d MMM yyyy").format(course.expiresAt!)}',
                    c: c,
                    color: course.isExpired ? c.red : null),
              if (course.category != null)
                _InfoChip(
                    icon: Icons.label_outline,
                    label: course.category!,
                    c: c),
            ],
          ),

          // Progress bar
          if (course.totalClasses != null && course.totalClasses! > 0) ...[
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: course.progress,
                    minHeight: 5,
                    backgroundColor: c.bg4,
                    color: c.green,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(course.progress * 100).toStringAsFixed(0)}% complete',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: c.text3),
              ),
            ]),
          ],
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final AppColors c;
  final Color? color;
  const _InfoChip(
      {required this.icon, required this.label, required this.c, this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: (color ?? c.green).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 13, color: color ?? c.green),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: color ?? c.text2)),
        ]),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// TAB 1 — CLASSES  (Upcoming/Live  |  Completed)
// ─────────────────────────────────────────────────────────────────────────────

class _ClassesTab extends StatefulWidget {
  final CourseDetail detail;
  final AppColors c;
  const _ClassesTab({required this.detail, required this.c});

  @override
  State<_ClassesTab> createState() => _ClassesTabState();
}

class _ClassesTabState extends State<_ClassesTab>
    with SingleTickerProviderStateMixin {
  late final TabController _inner;

  @override
  void initState() {
    super.initState();
    _inner = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _inner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return Column(
      children: [
        Container(
          color: c.bg2,
          child: TabBar(
            controller: _inner,
            indicatorColor: c.green,
            indicatorWeight: 2,
            labelColor: c.green,
            unselectedLabelColor: c.text3,
            labelStyle:
                const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            tabs: [
              Tab(
                  text:
                      'Upcoming / Live (${widget.detail.upcomingAndLive.length})'),
              Tab(
                  text:
                      'Completed (${widget.detail.completed.length})'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _inner,
            children: [
              _ClassList(
                classes: widget.detail.upcomingAndLive,
                c: c,
                emptyLabel: 'No upcoming classes',
              ),
              _ClassList(
                classes: widget.detail.completed,
                c: c,
                emptyLabel: 'No completed classes yet',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ClassList extends StatelessWidget {
  final List<CourseClass> classes;
  final AppColors c;
  final String emptyLabel;
  const _ClassList(
      {required this.classes, required this.c, required this.emptyLabel});

  @override
  Widget build(BuildContext context) {
    if (classes.isEmpty) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.video_library_outlined, size: 44, color: c.text3),
          const SizedBox(height: 10),
          Text(emptyLabel,
              style: TextStyle(color: c.text3, fontSize: 14)),
        ]),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: classes.length,
      separatorBuilder: (_, __) =>
          Divider(height: 1, color: c.divider, indent: 16),
      itemBuilder: (ctx, i) => _ClassTile(cls: classes[i], c: c),
    );
  }
}

class _ClassTile extends StatelessWidget {
  final CourseClass cls;
  final AppColors c;
  const _ClassTile({required this.cls, required this.c});

  @override
  Widget build(BuildContext context) {
    final isLive      = cls.status == ClassStatus.live;
    final isCompleted = cls.status == ClassStatus.completed;
    final Color accent = isLive
        ? Colors.red
        : isCompleted
            ? c.green
            : c.text2;

    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        width: 44, height: 44,
        decoration: BoxDecoration(
          color: accent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          isLive
              ? Icons.radio_button_checked
              : isCompleted
                  ? Icons.check_circle_outline
                  : Icons.schedule,
          color: accent,
          size: 22,
        ),
      ),
      title: Text(cls.title,
          style: TextStyle(
              fontWeight: FontWeight.w600, fontSize: 14, color: c.text)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (cls.scheduledAt != null) ...[
            const SizedBox(height: 3),
            Text(
              DateFormat('EEE, d MMM yyyy · h:mm a').format(cls.scheduledAt!),
              style: TextStyle(fontSize: 12, color: c.text3),
            ),
          ],
          if (cls.durationMinutes != null) ...[
            const SizedBox(height: 2),
            Text('${cls.durationMinutes} min',
                style: TextStyle(fontSize: 11, color: c.text3)),
          ],
        ],
      ),
      trailing: isLive
          ? _JoinButton(url: cls.meetingUrl, c: c)
          : isCompleted && cls.recordingUrl != null
              ? _RecordingButton(url: cls.recordingUrl!, c: c)
              : null,
      onTap: () => _showClassDetail(context),
    );
  }

  void _showClassDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _ClassDetailSheet(cls: cls, c: c),
    );
  }
}

class _JoinButton extends StatelessWidget {
  final String? url;
  final AppColors c;
  const _JoinButton({this.url, required this.c});

  @override
  Widget build(BuildContext context) => ElevatedButton(
        onPressed: url != null ? () => _open(url!) : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text('Join',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      );

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}

class _RecordingButton extends StatelessWidget {
  final String url;
  final AppColors c;
  const _RecordingButton({required this.url, required this.c});

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: () async {
          final uri = Uri.parse(url);
          if (await canLaunchUrl(uri)) await launchUrl(uri);
        },
        icon: const Icon(Icons.play_circle_outline, size: 16),
        label: const Text('Watch',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
}

class _ClassDetailSheet extends StatelessWidget {
  final CourseClass cls;
  final AppColors c;
  const _ClassDetailSheet({required this.cls, required this.c});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      maxChildSize:     0.85,
      expand: false,
      builder: (ctx, sc) => ListView(
        controller: sc,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Center(
            child: Container(
              width: 36, height: 4,
              decoration: BoxDecoration(
                  color: c.bg4, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 18),
          Text(cls.title,
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 8),
          if (cls.description != null && cls.description!.isNotEmpty) ...[
            Text(cls.description!,
                style: TextStyle(fontSize: 14, color: c.text2, height: 1.5)),
            const SizedBox(height: 12),
          ],
          if (cls.scheduledAt != null)
            _Row(c, Icons.schedule, 'Date & Time',
                DateFormat('EEEE, d MMMM yyyy · h:mm a')
                    .format(cls.scheduledAt!)),
          if (cls.durationMinutes != null)
            _Row(c, Icons.timer_outlined, 'Duration',
                '${cls.durationMinutes} minutes'),
          if (cls.teacherName != null)
            _Row(c, Icons.person_outline, 'Teacher', cls.teacherName!),
          _Row(c, Icons.info_outline, 'Status', cls.status.name.toUpperCase()),
        ],
      ),
    );
  }

  Widget _Row(AppColors c, IconData icon, String label, String value) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Icon(icon, size: 18, color: c.green),
          const SizedBox(width: 10),
          Text('$label: ',
              style: TextStyle(color: c.text3, fontSize: 13)),
          Expanded(
              child: Text(value,
                  style: TextStyle(
                      color: c.text,
                      fontSize: 13,
                      fontWeight: FontWeight.w500))),
        ]),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// TAB 2 — MATERIALS
// ─────────────────────────────────────────────────────────────────────────────

class _MaterialsTab extends StatelessWidget {
  final List<CourseMaterial> materials;
  final AppColors c;
  const _MaterialsTab({required this.materials, required this.c});

  @override
  Widget build(BuildContext context) {
    if (materials.isEmpty) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.folder_open_outlined, size: 44, color: c.text3),
          const SizedBox(height: 10),
          Text('No materials yet',
              style: TextStyle(color: c.text3, fontSize: 14)),
        ]),
      );
    }

    // Group by type
    final grouped = <MaterialType, List<CourseMaterial>>{};
    for (final m in materials) {
      grouped.putIfAbsent(m.type, () => []).add(m);
    }

    // Order: pdf → docx → voice → image → other
    const order = [
      MaterialType.pdf,
      MaterialType.docx,
      MaterialType.voice,
      MaterialType.image,
      MaterialType.other,
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: order
          .where((t) => grouped.containsKey(t))
          .expand((type) => [
                _MaterialSectionHeader(type: type, c: c),
                ...grouped[type]!.map(
                    (m) => _MaterialTile(material: m, c: c)),
              ])
          .toList(),
    );
  }
}

class _MaterialSectionHeader extends StatelessWidget {
  final MaterialType type;
  final AppColors c;
  const _MaterialSectionHeader({required this.type, required this.c});

  @override
  Widget build(BuildContext context) {
    final label = switch (type) {
      MaterialType.pdf   => '📄  PDF Documents',
      MaterialType.docx  => '📝  Word Documents',
      MaterialType.voice => '🎧  Audio',
      MaterialType.image => '🖼️  Images',
      MaterialType.other => '📁  Other Files',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Text(label,
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: c.text3)),
    );
  }
}

class _MaterialTile extends StatelessWidget {
  final CourseMaterial material;
  final AppColors c;
  const _MaterialTile({required this.material, required this.c});

  @override
  Widget build(BuildContext context) {
    final icon  = _icon();
    final color = _color();

    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 44, height: 44,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(material.title,
          style: TextStyle(
              fontWeight: FontWeight.w600, fontSize: 14, color: c.text)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (material.description != null &&
              material.description!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(material.description!,
                style: TextStyle(fontSize: 12, color: c.text3),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
          if (material.fileSizeMb != null) ...[
            const SizedBox(height: 2),
            Text(
              '${material.fileSizeMb!.toStringAsFixed(1)} MB'
              '${material.uploadedAt != null
                  ? " · ${DateFormat("d MMM yyyy").format(material.uploadedAt!)}"
                  : ""}',
              style: TextStyle(fontSize: 11, color: c.text3),
            ),
          ],
        ],
      ),
      trailing: Icon(Icons.open_in_new_rounded, size: 18, color: c.text3),
      onTap: () => _open(context),
    );
  }

  IconData _icon() => switch (material.type) {
        MaterialType.pdf   => Icons.picture_as_pdf_outlined,
        MaterialType.docx  => Icons.description_outlined,
        MaterialType.voice => Icons.headphones_outlined,
        MaterialType.image => Icons.image_outlined,
        MaterialType.other => Icons.insert_drive_file_outlined,
      };

  Color _color() => switch (material.type) {
        MaterialType.pdf   => Colors.red,
        MaterialType.docx  => Colors.blue,
        MaterialType.voice => Colors.purple,
        MaterialType.image => Colors.orange,
        MaterialType.other => Colors.grey,
      };

  void _open(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MaterialViewerScreen(material: material),
      ),
    );
  }
}
