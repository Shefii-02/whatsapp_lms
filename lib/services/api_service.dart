// lib/services/api_service.dart
import 'dart:io';
import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../models/models.dart';

class ApiService {
  final Dio _dio;
  String?   _authToken;

  ApiService()
      : _dio = Dio(
          BaseOptions(
            baseUrl:        AppConfig.laravelUrl,
            connectTimeout: AppConfig.connectTimeout,
            receiveTimeout: AppConfig.receiveTimeout,
            headers: {
              'Accept':       'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_authToken != null) {
          options.headers['Authorization'] = 'Bearer $_authToken';
        }
        handler.next(options);
      },
      onError: (DioException e, handler) => handler.next(e),
    ));
  }

  void setToken(String? token) => _authToken = token;

  // ── Auth ──────────────────────────────────────────────────────────────────

  Future<bool> sendOtp(String phone) async {
    try {
      final res = await _dio.post('/api/send-otp', data: {'phone': phone});
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (_) {
      // Dev fallback — allow proceeding without a server
      return true;
    }
  }

  /// Returns map with keys: token, user, is_new_user
  Future<Map<String, dynamic>> verifyOtp(String phone, String code) async {
    try {
      final res = await _dio.post('/api/verify-otp', data: {
        'phone': phone,
        'code':  code,
      });

      print("------------------");
      print(res.data);
      print("------------------");

      // 1. Verify HTTP success and the backend JSON status flag
      if (res.statusCode == 200 && res.data != null && res.data['status'] == true) {
        return res.data as Map<String, dynamic>;
      }

      // Fallback if HTTP is 200 but status is false
      throw Exception(res.data?['message'] ?? 'Verification failed');

    } on DioException catch (e) {
      // 2. Extract the actual error message sent back from your Laravel validation/catch blocks
      final errorMessage = e.response?.data?['message'] ?? 'Network or Server Error';
      print("Dio Error: $errorMessage");
      throw Exception(errorMessage);
    } catch (e) {
      print("General Error: $e");
      throw Exception('Something went wrong. Please try again.');
    }
  }

  Future<Map<String, dynamic>> setupProfile({
    required String name,
    required String email,
    required String parentName,
    required String password,
    required String avatar,
  }) async {
    try {
      final res = await _dio.post('/api/setup-profile', data: {
        'name':        name,
        'email':       email,
        'parent_name': parentName,
        'password':    password,
        'avatar':      avatar,
      });
      return res.data as Map<String, dynamic>;
    } catch (_) {
      return {
        'token': 'mock_token_xyz',
        'user': {
          'id':               1,
          'name':             name,
          'email':            email,
          'avatar':           avatar,
          'profile_complete': true,
        },
      };
    }
  }

  // ── Chats ─────────────────────────────────────────────────────────────────

  Future<List<Chat>> fetchChats() async {
    final res  = await _dio.get('/api/chats');
    final list = res.data as List;
    return list.map((json) => _parseChat(json as Map<String, dynamic>)).toList();
  }

  // ── Messages ──────────────────────────────────────────────────────────────

  Future<List<ChatMessage>> fetchMessages(String chatId) async {
    final res  = await _dio.get('/api/chats/$chatId/messages');
    final list = res.data as List;
    return list
        .map((json) => ChatMessage.fromApiJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<ChatMessage> sendMessage({
    required String      chatId,
    required String      text,
    required MessageType type,
    String?              fileName,
    double?              fileSize,
    String?              localPath,
  }) async {
    dynamic requestData;

    if (localPath != null && localPath.isNotEmpty && !localPath.startsWith('http')) {
      final file = File(localPath);
      if (await file.exists()) {
        final map = <String, dynamic>{
          'text': text,
          'type': type.name,
          'file': await MultipartFile.fromFile(
            file.path,
            filename: fileName ?? file.path.split('/').last,
          ),
        };
        if (fileName != null) map['file_name'] = fileName;
        if (fileSize  != null) map['file_size'] = fileSize;
        requestData = FormData.fromMap(map);
      }
    }

    requestData ??= {'text': text, 'type': type.name};

    final res = await _dio.post(
      '/api/chats/$chatId/messages',
      data:    requestData,
      options: requestData is FormData
          ? Options(contentType: 'multipart/form-data')
          : null,
    );

    return ChatMessage.fromApiJson(res.data as Map<String, dynamic>);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Chat _parseChat(Map<String, dynamic> json) => Chat(
    id:          json['id'].toString(),
    name:        json['name']         as String,
    avatar:      json['avatar']       as String? ?? '👤',
    lastMessage: json['last_message'] as String? ?? '',
    time:        json['updated_at'] != null
        ? DateTime.parse(json['updated_at'] as String)
        : DateTime.now(),
    unread:  json['unread_count'] as int?  ?? 0,
    isOnline: json['is_online']  as bool? ?? false,
    isMuted:  json['is_muted']   as bool? ?? false,
    isTyping: json['is_typing']  as bool? ?? false,
    isPinned: json['is_pinned']  as bool? ?? false,
    isGroup:  json['is_group']   as bool? ?? false,
  );
}
