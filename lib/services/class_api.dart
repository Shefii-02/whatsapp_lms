// lib/services/class_api.dart

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../models/class_model.dart';

final classApiProvider = Provider<ClassApi>((ref) => ClassApi._());

class ClassApi {
  ClassApi._();

  Dio? _dio;

  Future<void> init() async {
    if (_dio != null) return;
    _dio = Dio(
      BaseOptions(
        baseUrl:        '${AppConfig.laravelUrl}/api',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept':       'application/json',
        },
      ),
    );

    _dio!.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('auth_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          debugPrint('ClassApi error [${error.response?.statusCode}]: '
              '${error.response?.data}');
          handler.next(error);
        },
      ),
    );
  }

  Dio get _client {
    if (_dio == null) throw StateError('ClassApi not initialised');
    return _dio!;
  }

  // ── Fetch today's classes ──────────────────────────────────────────────────
  Future<List<ClassModel>> getTodayClasses() async {
    await init();
    final res = await _client.get('/classes/today');
    final list = res.data['data'] as List? ?? [];
    return list
        .map((e) => ClassModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}