// lib/screens/courses/courses_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../models/course_models.dart';
import '../../services/course_service.dart';
import '../../theme/app_theme.dart';
import '../../providers/service_providers.dart';
import 'course_detail_screen.dart';

// ── Provider ──────────────────────────────────────────────────────────────────

final courseServiceProvider = Provider<CourseService>((ref) {
  final dio = ref.watch(apiServiceProvider).dio;
  return CourseService(dio: dio);
});

final myCoursesProvider = FutureProvider<List<Course>>((ref) {
  return ref.watch(courseServiceProvider).getMyCourses();
});

// ── Screen ────────────────────────────────────────────────────────────────────

class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c       = AppColors.of(context);
    final courses = ref.watch(myCoursesProvider);

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg2,
        title: Text('My Courses',
            style: TextStyle(
                color: c.text, fontWeight: FontWeight.w700, fontSize: 18)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: c.text),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: c.text2),
            onPressed: () => ref.invalidate(myCoursesProvider),
          ),
        ],
      ),
      body: courses.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error:   (e, _) => _ErrorView(error: e.toString(),
            onRetry: () => ref.invalidate(myCoursesProvider)),
        data:    (list) {
          if (list.isEmpty) return _EmptyState(c: c);

          // Split active vs expired
          final active  = list.where((c) => !c.isExpired).toList();
          final expired = list.where((c) => c.isExpired).toList();

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(myCoursesProvider),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                if (active.isNotEmpty) ...[
                  _SectionHeader('ACTIVE (${active.length})', c),
                  ...active.map((course) => _CourseCard(course: course, c: c)),
                ],
                if (expired.isNotEmpty) ...[
                  _SectionHeader('EXPIRED (${expired.length})', c),
                  ...expired.map((course) => _CourseCard(
                        course: course, c: c, dimmed: true)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Course card ───────────────────────────────────────────────────────────────

class _CourseCard extends StatelessWidget {
  final Course course;
  final AppColors c;
  final bool dimmed;

  const _CourseCard({
    required this.course,
    required this.c,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    final progress = course.progress;

    return Opacity(
      opacity: dimmed ? 0.55 : 1.0,
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => CourseDetailScreen(courseId: course.id,
                  courseName: course.name)),
        ),
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          decoration: BoxDecoration(
            color: c.bg2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.divider, width: 0.5),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header row ───────────────────────────────────────────────
                Row(
                  children: [
                    // Course icon
                    Container(
                      width: 46, height: 46,
                      decoration: BoxDecoration(
                        color: c.bg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.menu_book_rounded,
                          color: c.green, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(course.name,
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: c.text),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                          if (course.teacherName != null) ...[
                            const SizedBox(height: 3),
                            Text(course.teacherName!,
                                style: TextStyle(
                                    fontSize: 12, color: c.text3)),
                          ],
                        ],
                      ),
                    ),
                    // Status badge
                    _StatusBadge(
                      label: dimmed
                          ? 'Expired'
                          : course.status == 'active'
                              ? 'Active'
                              : course.status,
                      color: dimmed ? c.red : c.green,
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // ── Stats row ────────────────────────────────────────────────
                Row(
                  children: [
                    _StatChip(
                      icon: Icons.video_library_outlined,
                      label:
                          '${course.completedClasses ?? 0}/${course.totalClasses ?? 0} classes',
                      c: c,
                    ),
                    const SizedBox(width: 10),
                    if (course.expiresAt != null)
                      _StatChip(
                        icon: Icons.calendar_today_outlined,
                        label: dimmed
                            ? 'Expired ${DateFormat("d MMM").format(course.expiresAt!)}'
                            : 'Until ${DateFormat("d MMM yyyy").format(course.expiresAt!)}',
                        c: c,
                        color: dimmed ? c.red : null,
                      ),
                  ],
                ),

                // ── Progress bar ─────────────────────────────────────────────
                if (course.totalClasses != null &&
                    course.totalClasses! > 0) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 5,
                            backgroundColor: c.bg4,
                            color: dimmed ? c.text3 : c.green,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${(progress * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: c.text3),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  final AppColors c;
  const _SectionHeader(this.label, this.c);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Text(label,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: c.text3)),
      );
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8)),
        child: Text(label,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w700, color: color)),
      );
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final AppColors c;
  final Color? color;
  const _StatChip(
      {required this.icon, required this.label, required this.c, this.color});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color ?? c.text3),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: color ?? c.text3,
                  fontWeight: FontWeight.w500)),
        ],
      );
}

class _EmptyState extends StatelessWidget {
  final AppColors c;
  const _EmptyState({required this.c});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.school_outlined, size: 56, color: c.text3),
          const SizedBox(height: 14),
          Text('No courses yet',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: c.text2)),
          const SizedBox(height: 6),
          Text('Your enrolled courses will appear here',
              style: TextStyle(fontSize: 13, color: c.text3)),
        ]),
      );
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child:
              Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.error_outline, size: 44),
            const SizedBox(height: 10),
            Text(error,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 14),
            ElevatedButton(
                onPressed: onRetry, child: const Text('Retry')),
          ]),
        ),
      );
}
