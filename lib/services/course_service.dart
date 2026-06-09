// lib/features/courses/services/course_service.dart

import 'package:dio/dio.dart';
import '../models/course_models.dart';

class CourseService {
  final Dio dio;
  const CourseService({required this.dio});

  // GET /api/courses  — my purchased/enrolled courses
  Future<List<Course>> getMyCourses() async {
    try {
      final res = await dio.get('/api/my_courses');
      print(res.data['data']);
      final list = res.data['data'] as List? ?? res.data as List;
      return list.map((e) => Course.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Failed to load courses');
    }
  }

  // GET /api/courses/{id}  — full detail: classes + materials
  Future<CourseDetail> getCourseDetail(int id) async {
    try {
      final res = await dio.get('/api/my_courses/$id');
      return CourseDetail.fromJson(res.data['data'] ?? res.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Failed to load course');
    }
  }
}
