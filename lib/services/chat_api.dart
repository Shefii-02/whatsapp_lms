import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dummy_app/config/app_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

final chatApiProvider = Provider<ChatApi>((ref) => ChatApi._());

class ChatApi {
  ChatApi._();

  Dio? _dio;
  int _currentUserId = 0;

  final String baseUrl = '${AppConfig.laravelUrl}/api/chat';

  // ─────────────────────────────
  // INIT
  // ─────────────────────────────
  Future<void> init() async {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio!.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('auth_token');

          // print("🔐 TOKEN SENT: $token");

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          handler.next(options);
        },
        onError: (error, handler) {
          print("❌ API ERROR [${error.response?.statusCode}]");
          print("❌ DATA: ${error.response?.data}");
          handler.next(error);
        },
      ),
    );
  }

  // ─────────────────────────────
  // AUTH HELPERS
  // ─────────────────────────────
  void setCurrentUser(int id) {
    _currentUserId = id;
  }

  int get currentUserId => _currentUserId;

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // ─────────────────────────────
  // CONVERSATIONS
  // ─────────────────────────────
  Future<List<Conversation>> getConversations() async {
    if (_dio == null) {
      throw Exception("ChatApi not initialized. Call init() first.");
    }

    final res = await _dio!.get('/conversations');

    final data = res.data;

    // ✅ FIX: Laravel pagination uses "data"
    final List list = data['data'] ?? [];

    return list
        .map(
          (e) => Conversation.fromJson(
        e as Map<String, dynamic>,
        _currentUserId,
      ),
    )
        .toList();
  }

  Future<Conversation> createIndividual(
      int userId, {
        int? moduleId,
      }) async {


    final res = await _dio!.post(
      '/conversations',
      data: {
        'type': 'individual',
        'user_id': userId,
        if (moduleId != null) 'module_id': moduleId,
      },
    );

    return Conversation.fromJson(
      res.data['conversation'],
      _currentUserId,
    );
  }

  Future<Conversation> createGroup({
    required String title,
    required List<int> userIds,
    int? moduleId,
  }) async {
    final res = await _dio!.post(
      '/conversations',
      data: {
        'type': 'group',
        'title': title,
        'user_ids': userIds,
        if (moduleId != null) 'module_id': moduleId,
      },
    );

    return Conversation.fromJson(
      res.data['conversation'],
      _currentUserId,
    );
  }

  // ─────────────────────────────
  // ACTIONS
  // ─────────────────────────────
  Future<void> toggleMute(int convId) async {
    await _dio!.post('/conversations/$convId/mute');
  }

  Future<void> togglePin(int convId) async {
    await _dio!.post('/conversations/$convId/pin');
  }

  Future<void> leaveGroup(int convId) async {
    await _dio!.post('/conversations/$convId/leave');
  }

  // ─────────────────────────────
  // MESSAGES
  // ─────────────────────────────
  Future<Map<String, dynamic>> getMessages(
      int conversationId, {
        String? cursor,
      }) async {
    print(conversationId);
    print(cursor);
    final res = await _dio!.get(
      '/conversations/$conversationId/messages',
      queryParameters: {
        if (cursor != null) 'cursor': cursor,
      },
    );
    final list = (res.data['data'] as List? ?? [])
        .map(
          (e) => ChatMessage.fromJson(
        e as Map<String, dynamic>,
        _currentUserId,
      ),
    )
        .toList();

    return {
      'messages': list,
      'next_cursor': res.data['next_cursor'],
      'has_more': res.data['next_cursor'] != null,
    };
  }

  Future<ChatMessage> sendMessage({
    required int conversationId,
    required String text,
    MessageType type = MessageType.text,
    int? replyToId,
    File? file,
    void Function(int, int)? onProgress,
  }) async {
    dynamic body;

    if (file != null) {
      body = FormData.fromMap({
        'message': text,
        'type': type.apiValue,
        if (replyToId != null) 'reply_to_id': replyToId,
        'file': await MultipartFile.fromFile(file.path),
      });
    } else {
      body = {
        'message': text,
        'type': type.apiValue,
        if (replyToId != null) 'reply_to_id': replyToId,
      };
    }

    final res = await _dio!.post(
      '/conversations/$conversationId/messages',
      data: body,
      onSendProgress: onProgress,
    );

    return ChatMessage.fromJson(
      res.data['message'],
      _currentUserId,
    );
  }

  Future<void> markRead(int convId) async {
    await _dio!.post('/conversations/$convId/messages/read');
  }

  Future<void> deleteMessage(
      int convId,
      int msgId, {
        bool forEveryone = false,
      }) async {
    await _dio!.delete(
      '/conversations/$convId/messages/$msgId',
      data: {'for_everyone': forEveryone},
    );
  }

  Future<void> addReaction(
      int convId,
      int msgId,
      String emoji,
      ) async {
    await _dio!.post(
      '/conversations/$convId/messages/$msgId/react',
      data: {'reaction': emoji},
    );
  }

  Future<void> removeReaction(
      int convId,
      int msgId,
      ) async {
    await _dio!.delete(
      '/conversations/$convId/messages/$msgId/react',
    );
  }

  Future<void> sendTyping(int convId, bool typing) async {
    await _dio!.post(
      '/conversations/$convId/typing',
      data: {'typing': typing},
    );
  }

  Future<List<ChatMessage>> getPinnedMessages(int convId) async {
    final res = await _dio!.get(
      '/conversations/$convId/messages/pinned',
    );

    return (res.data['messages'] as List? ?? [])
        .map(
          (e) => ChatMessage.fromJson(
        e as Map<String, dynamic>,
        _currentUserId,
      ),
    )
        .toList();
  }

  Future<void> reportMessage(
      int convId,
      int msgId,
      String reason,
      ) async {
    await _dio!.post(
      '/conversations/$convId/messages/$msgId/report',
      data: {'reason': reason},
    );
  }

  Future<void> reportConversation(
      int convId,
      String reason,
      ) async {
    await _dio!.post(
      '/conversations/$convId/report',
      data: {'reason': reason},
    );
  }
}