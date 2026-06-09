import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/student_model.dart';
import '../../providers/course_call_provider.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

enum BottomSheetMode { call, notification }

class CallStudentsBottomSheet extends ConsumerStatefulWidget {
  final int courseId;
  final int conversationId;
  final BottomSheetMode mode;

  const CallStudentsBottomSheet({
    super.key,
    required this.courseId,
    required this.conversationId,
    required this.mode,
  });

  // ── Static helper to open the sheet ─────────────────────────────────────
  static Future<void> show(
    BuildContext context, {
    required int courseId,
    required int conversationId,
    required BottomSheetMode mode,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CallStudentsBottomSheet(
        courseId: courseId,
        conversationId: conversationId,
        mode: mode,
      ),
    );
  }

  @override
  ConsumerState<CallStudentsBottomSheet> createState() =>
      _CallStudentsBottomSheetState();
}

class _CallStudentsBottomSheetState
    extends ConsumerState<CallStudentsBottomSheet> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Clear selection on open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(selectedStudentIdsProvider.notifier).state = {};
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool get _isCall => widget.mode == BottomSheetMode.call;

  // ── Submit ────────────────────────────────────────────────────────────────
  Future<void> _submit(List<StudentModel> allStudents) async {
    final selected = ref.read(selectedStudentIdsProvider);
    if (selected.isEmpty) return;

    ref.read(callLoadingProvider.notifier).state = true;

    try {
      final courseId = widget.courseId;
      final endpoint =
          _isCall ? '/course/$courseId/call' : '/course/$courseId/notification';

      final res = await ApiService().postAlertNotification(
          endPoint: endpoint,
          courseId: courseId,
          studentIds: selected.toList());

      // await ApiService.instance.post(endpoint, data: {
      //   'conversation_id': widget.conversationId,
      //   'module_id':       widget.courseId,
      //   'student_ids':     selected.toList(),
      // });

      if (mounted) Navigator.of(context).pop();

      _showSuccess(_isCall
          ? 'Call sent to ${selected.length} student(s)'
          : 'Notification sent to ${selected.length} student(s)');
    } catch (e) {
      _showError('Failed: $e');
    } finally {
      ref.read(callLoadingProvider.notifier).state = false;
    }
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.green,
      behavior: SnackBarBehavior.floating,
    ));
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.red,
      behavior: SnackBarBehavior.floating,
    ));
  }

  // ── UI ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentsProvider(widget.courseId));
    final selected = ref.watch(selectedStudentIdsProvider);
    final isLoading = ref.watch(callLoadingProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.of(context).bg4,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // ── Handle ──────────────────────────────────────────────
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.of(context).text,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),

              // ── Header ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (_isCall ? Colors.blueAccent : Colors.orange)
                            .withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _isCall
                            ? Icons.call_rounded
                            : Icons.notifications_rounded,
                        color: _isCall ? Colors.blueAccent : Colors.orange,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isCall ? 'Call Students' : 'Notify Students',
                            style:  TextStyle(
                              color: AppColors.of(context).text,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (selected.isNotEmpty)
                            Text(
                              '${selected.length} selected',
                              style:  TextStyle(
                                color: AppColors.of(context).text,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Select All
                    studentsAsync.whenOrNull(
                          data: (students) => TextButton(
                            onPressed: () {
                              final ids = ref.read(selectedStudentIdsProvider);
                              ref
                                      .read(selectedStudentIdsProvider.notifier)
                                      .state =
                                  ids.length == students.length
                                      ? {}
                                      : students.map((s) => s.id).toSet();
                            },
                            child: Text(
                              selected.length ==
                                      (studentsAsync.value?.length ?? 0)
                                  ? 'Deselect All'
                                  : 'Select All',
                              style: const TextStyle(
                                color: Colors.green,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ) ??
                        const SizedBox(),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ── Search ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchCtrl,
                  style: const TextStyle(color: Colors.black),
                  decoration: InputDecoration(
                    hintText: 'Search students...',
                    hintStyle: const TextStyle(color: Colors.black),
                    prefixIcon: const Icon(Icons.search, color: Colors.green),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.07),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon:
                                const Icon(Icons.clear, color: Colors.green),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (v) =>
                      setState(() => _searchQuery = v.toLowerCase()),
                ),
              ),

              const SizedBox(height: 8),
              const Divider(color: Colors.white12, height: 1),

              // ── Student list ─────────────────────────────────────────
              Expanded(
                child: studentsAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  ),
                  error: (e, _) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline,
                            color: Colors.red, size: 40),
                        const SizedBox(height: 8),
                        Text('$e',
                            style: const TextStyle(color: Colors.red)),
                        TextButton(
                          onPressed: () =>
                              ref.invalidate(studentsProvider(widget.courseId)),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                  data: (students) {
                    final filtered = _searchQuery.isEmpty
                        ? students
                        : students
                            .where(
                              (s) =>
                                  s.name.toLowerCase().contains(_searchQuery) ||
                                  s.email.toLowerCase().contains(_searchQuery),
                            )
                            .toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person_search,
                                color: Colors.white24, size: 48),
                            const SizedBox(height: 10),
                            const Text('No students found',
                                style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final student = filtered[i];
                        final isSelected = selected.contains(student.id);

                        return _StudentTile(
                          student: student,
                          isSelected: isSelected,
                          onTap: () {
                            final ids = Set<int>.from(
                              ref.read(selectedStudentIdsProvider),
                            );
                            isSelected
                                ? ids.remove(student.id)
                                : ids.add(student.id);
                            ref
                                .read(selectedStudentIdsProvider.notifier)
                                .state = ids;
                          },
                        );
                      },
                    );
                  },
                ),
              ),

              // ── Submit button ────────────────────────────────────────
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: selected.isEmpty || isLoading
                          ? null
                          : () => _submit(studentsAsync.value ?? []),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _isCall ? Colors.green : Colors.orange,
                        disabledBackgroundColor: Colors.grey.withOpacity(0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isCall
                                      ? Icons.call_rounded
                                      : Icons.send_rounded,
                                  size: 18,color:  selected.isEmpty ? Colors.black : Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  selected.isEmpty
                                      ? (_isCall
                                          ? 'Select students to call'
                                          : 'Select students to notify')
                                      : (_isCall
                                          ? 'Call ${selected.length} Student(s)'
                                          : 'Notify ${selected.length} Student(s)'),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: selected.isEmpty ? Colors.black : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Student tile ──────────────────────────────────────────────────────────
class _StudentTile extends StatelessWidget {
  final StudentModel student;
  final bool isSelected;
  final VoidCallback onTap;

  const _StudentTile({
    required this.student,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.black.withOpacity(0.12)
              : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? Colors.blueAccent.withOpacity(0.4)
                : Colors.green,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 22,
              backgroundColor: Colors.blueAccent.withOpacity(0.2),
              backgroundImage:
                  student.avatar != null ? NetworkImage(student.avatar!) : null,
              child: student.avatar == null
                  ? Text(
                      student.name.isNotEmpty
                          ? student.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.blueAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  : null,
            ),

            const SizedBox(width: 12),

            // Name + email
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(student.name,
                      style: TextStyle(
                        color: isSelected ? Colors.black : Colors.black,
                        fontSize: 14,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                      )),
                  const SizedBox(height: 2),
                  Text(student.email,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                      )),
                ],
              ),
            ),

            // Checkbox
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? Colors.blueAccent : Colors.transparent,
                border: Border.all(
                  color: isSelected ? Colors.blueAccent : Colors.green,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
