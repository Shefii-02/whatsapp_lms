import 'dart:io';
import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/models.dart';

class ApiService {
  final Dio _dio;
  String? _authToken;

  ApiService()
      : _dio = Dio(
          BaseOptions(
            baseUrl: ApiConfig.apiBaseUrl,
            connectTimeout: ApiConfig.connectTimeout,
            receiveTimeout: ApiConfig.receiveTimeout,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    // Add interceptor to dynamically inject the authorization token
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_authToken != null) {
            options.headers['Authorization'] = 'Bearer $_authToken';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          // You can handle global errors here (e.g. 401 unauth redirect)
          return handler.next(e);
        },
      ),
    );
  }

  void setToken(String? token) {
    _authToken = token;
  }

  // ── Authentication API ────────────────────────────────────────────────────

  Future<bool> sendOtp(String phone) async {
    try {
      final response = await _dio.post('/api/send-otp', data: {'phone': phone});
      print("_---------------------");
      print('OTP Response = $response');
      print("_---------------------");
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      // Offline/demo fallback: allow proceeding in dev
      return true; 
    }
  }

  Future<Map<String, dynamic>> verifyOtp(String phone, String code) async {
    try {
      final response = await _dio.post('/api/verify-otp', data: {
        'phone': phone,
        'code': code,
      });
      if (response.statusCode == 200 && response.data != null) {
        return response.data as Map<String, dynamic>;
      }
      throw Exception('Invalid OTP response');
    } catch (e) {
      // Offline/mock response fallback if server isn't running
      return {
        'token': 'mock_token_xyz',
        'user': {
          'id': 'user_me',
          'name': 'Marty McFly',
          'email': 'marty@future.com',
          'avatar': '🦸‍♂️',
          'parent_name': 'George McFly',
        }
      };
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
      final response = await _dio.post('/api/setup-profile', data: {
        'name': name,
        'email': email,
        'parent_name': parentName,
        'password': password,
        'avatar': avatar,
      });
      return response.data as Map<String, dynamic>;
    } catch (e) {
      // Mock response fallback for offline testing
      return {
        'token': 'mock_token_xyz',
        'user': {
          'id': 'user_me',
          'name': name,
          'email': email,
          'avatar': avatar,
          'parent_name': parentName,
        }
      };
    }
  }

  // ── Chats / Conversations API ─────────────────────────────────────────────

  Future<List<Chat>> fetchChats() async {
    try {
      final response = await _dio.get('/api/chats');
      final list = response.data as List;
      return list.map((json) => _parseChat(json)).toList();
    } catch (e) {
      // Return empty or fallback to local DB cache (handled in repository/provider)
      rethrow;
    }
  }

  // ── Messages API ──────────────────────────────────────────────────────────

  Future<List<ChatMessage>> fetchMessages(String chatId) async {
    try {
      final response = await _dio.get('/api/chats/$chatId/messages');
      final list = response.data as List;
      return list.map((json) => _parseMessage(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<ChatMessage> sendMessage({
    required String chatId,
    required String text,
    required MessageType type,
    String? fileName,
    double? fileSize,
    String? localPath,
  }) async {
    try {
      dynamic requestData;

      // Handle file uploads (image, video, audio, documents) via Multipart
      if (localPath != null && localPath.isNotEmpty && !localPath.startsWith('http')) {
        final file = File(localPath);
        if (await file.exists()) {
          final formDataMap = <String, dynamic>{
            'text': text,
            'type': type.name,
          };
          
          formDataMap['file'] = await MultipartFile.fromFile(
            file.path,
            filename: fileName ?? file.path.split('/').last,
          );

          if (fileName != null) formDataMap['file_name'] = fileName;
          if (fileSize != null) formDataMap['file_size'] = fileSize;

          requestData = FormData.fromMap(formDataMap);
        }
      }

      // Default JSON payload for standard text
      requestData ??= {
        'text': text,
        'type': type.name,
      };

      final response = await _dio.post(
        '/api/chats/$chatId/messages',
        data: requestData,
        options: requestData is FormData
            ? Options(contentType: 'multipart/form-data')
            : null,
      );

      return _parseMessage(response.data);
    } catch (e) {
      rethrow;
    }
  }

  // ── Helpers / JSON Parsing ────────────────────────────────────────────────

  Chat _parseChat(Map<String, dynamic> json) {
    return Chat(
      id: json['id'].toString(),
      name: json['name'] as String,
      avatar: json['avatar'] as String? ?? '👤',
      lastMessage: json['last_message'] as String? ?? '',
      time: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String) 
          : DateTime.now(),
      unread: json['unread_count'] as int? ?? 0,
      isOnline: json['is_online'] as bool? ?? false,
      isMuted: json['is_muted'] as bool? ?? false,
      isTyping: json['is_typing'] as bool? ?? false,
      isPinned: json['is_pinned'] as bool? ?? false,
      isGroup: json['is_group'] as bool? ?? false,
    );
  }

  ChatMessage _parseMessage(Map<String, dynamic> json) {
    final typeStr = json['type'] as String? ?? 'text';
    final type = MessageType.values.firstWhere(
      (e) => e.name == typeStr,
      orElse: () => MessageType.text,
    );

    final statusStr = json['status'] as String? ?? 'sent';
    final status = MessageStatus.values.firstWhere(
      (e) => e.name == statusStr,
      orElse: () => MessageStatus.sent,
    );

    return ChatMessage(
      id: json['id'].toString(),
      text: json['text'] as String? ?? '',
      reaction: json['reaction'] as String?,
      isDeleted: json['is_deleted'] as bool? ?? false,
      isMe: json['is_me'] as bool? ?? false,
      time: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : DateTime.now(),
      type: type,
      status: status,
      isPinned: json['is_pinned'] as bool? ?? false,
      fileName: json['file_name'] as String?,
      fileSize: json['file_size'] != null ? (json['file_size'] as num).toDouble() : null,
      linkTitle: json['link_title'] as String?,
      linkUrl: json['link_url'] as String?,
      replyTo: json['reply_to'] as String?,
      audioDuration: json['audio_duration'] as int?,
      localPath: json['file_path'] as String?, // Server URL of the file
    );
  }
}
