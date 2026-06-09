import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/student_model.dart';
import '../services/api_service.dart';

// ── Student list state ────────────────────────────────────────────────────
final studentsProvider = FutureProvider.family<List<StudentModel>, int>(
  (ref, courseId) async {
    final res = await ApiService().getCourseStudents(courseId: courseId);
    final list = res.data['students'] as List;
    return list.map((e) => StudentModel.fromJson(e)).toList();
  },
);

// ── Selected student IDs ──────────────────────────────────────────────────
final selectedStudentIdsProvider = StateProvider<Set<int>>((ref) => {});

// ── Loading state ─────────────────────────────────────────────────────────
final callLoadingProvider = StateProvider<bool>((ref) => false);
