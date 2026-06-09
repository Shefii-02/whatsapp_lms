// lib/services/chat_api.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../config/app_config.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../screens/chat/media_links_docs_sheet.dart';

final chatApiProvider = Provider<ChatApi>((ref) => ChatApi._());

class ChatApi {
  ChatApi._();

  Dio? _dio;
  int _currentUserId = 0;

  // FIX: navigatorKey should be provided externally (e.g. from main.dart)
  // rather than living inside a service, so the app has a single key.
  // Kept here for minimal-change compatibility but marked for extraction.
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  final String baseUrl = '${AppConfig.laravelUrl}/api/chat';

  // ─────────────────────────────────────────────────────────────────────────
  //  INIT
  // ─────────────────────────────────────────────────────────────────────────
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
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          debugPrint('❌ API ERROR [${error.response?.statusCode}]');
          debugPrint('❌ DATA: ${error.response?.data}');
          if (error.response?.statusCode == 401) {
            await logout();
            return;
          }
          handler.next(error);
        },
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  LOGOUT
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    const storage = FlutterSecureStorage();
    await storage.deleteAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      '/login',
      (route) => false,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  GUARD — throws if init() was not called
  // ─────────────────────────────────────────────────────────────────────────
  // FIX: several methods were calling _dio! without a null check.
  // Centralise the guard here so every method benefits.
  Dio get _client {
    if (_dio == null)
      throw StateError('ChatApi not initialised — call init() first.');
    return _dio!;
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  AUTH HELPERS
  // ─────────────────────────────────────────────────────────────────────────
  void setCurrentUser(int id) => _currentUserId = id;
  int get currentUserId => _currentUserId;

  // ─────────────────────────────────────────────────────────────────────────
  //  CONVERSATIONS
  // ─────────────────────────────────────────────────────────────────────────
  Future<List<Conversation>> getConversations() async {
    final res = await _client.get('/conversations');
    final List list = res.data['data'] ?? [];

    return list
        .map(
          (e) => Conversation.fromJson(
            e as Map<String, dynamic>,
            _currentUserId,
          ),
        )
        .toList();
  }

  Future<Conversation> createIndividual(int userId, {int? moduleId}) async {
    final res = await _client.post('/conversations', data: {
      'type': 'individual',
      'user_id': userId,
      if (moduleId != null) 'module_id': moduleId,
    });
    return Conversation.fromJson(res.data['conversation'], _currentUserId);
  }

  Future<Conversation> createGroup({
    required String title,
    required List<int> userIds,
    int? moduleId,
  }) async {
    final res = await _client.post('/conversations', data: {
      'type': 'group',
      'title': title,
      'user_ids': userIds,
      if (moduleId != null) 'module_id': moduleId,
    });
    return Conversation.fromJson(res.data['conversation'], _currentUserId);
  }

  Future<void> togglePinConversation(int conversationId) async {
    await _client.post(
      '/conversations/$conversationId/pin',
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  CONVERSATION ACTIONS
  // ─────────────────────────────────────────────────────────────────────────
  Future<bool> toggleMute(int convId) async {
    final res = await _client.post('/conversations/$convId/mute');
    return res.data['is_muted'] == true;
  }

  Future<void> togglePin(int convId) async {
    await _client.post('/conversations/$convId/pin');
  }

  Future<void> leaveGroup(int convId) async {
    await _client.delete('/conversations/$convId/leave');
    print('left processing');
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  MESSAGES
  // ─────────────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getMessages(
    int conversationId, {
    String? cursor,
  }) async {
    final res = await _client.get(
      '/conversations/$conversationId/messages',
      queryParameters: {if (cursor != null) 'cursor': cursor},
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
      // FIX: has_more was derived only from next_cursor presence — also
      // respect an explicit has_more field from the API when it exists
      'has_more': res.data['has_more'] ?? (res.data['next_cursor'] != null),
    };
  }

  Future<ChatMessage> sendMessage({
    required int conversationId,
    required String text,
    MessageType type = MessageType.text,
    int? replyToId,
    File? file,
    int? duration,
    void Function(int, int)? onProgress,
  }) async {
    dynamic body;
    if (file != null) {
      body = FormData.fromMap({
        'message': text,
        'type': type.apiValue,
        if (replyToId != null) 'reply_to_id': replyToId,
        if (duration  != null) 'duration':    duration,
        'file': await MultipartFile.fromFile(file.path),
      });
    } else {
      body = {
        'message': text,
        'type': type.apiValue,
        if (duration  != null) 'duration':    duration,
        if (replyToId != null) 'reply_to_id': replyToId,
      };
    }

    final res = await _client.post(
      '/conversations/$conversationId/messages',
      data: body,
      onSendProgress: onProgress,
    );
    return ChatMessage.fromJson(res.data['message'], _currentUserId);
  }

  Future<void> markRead(int convId) async {
    await _client.post('/conversations/$convId/messages/read');
  }

  Future<void> deleteMessage(
    int convId,
    int msgId, {
    bool forEveryone = false,
  }) async {
    await _client.delete(
      '/conversations/$convId/messages/$msgId',
      data: {'for_everyone': forEveryone},
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  PIN MESSAGE
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> togglePinMessage(int convId, int msgId) async {
    await _client.post('/conversations/$convId/messages/$msgId/pin');
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  REACTIONS
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> addReaction(int convId, int msgId, String emoji) async {
    await _client.post(
      '/conversations/$convId/messages/$msgId/react',
      data: {'reaction': emoji},
    );
  }

  Future<void> removeReaction(int convId, int msgId) async {
    await _client.delete('/conversations/$convId/messages/$msgId/react');
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  TYPING
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> sendTyping(int convId, bool typing) async {
    // FIX: wrap in try/catch — typing is a fire-and-forget signal;
    // a network error here should never surface to the user
    try {
      await _client.post(
        '/conversations/$convId/typing',
        data: {'typing': typing},
      );
    } catch (_) {}
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  PINNED MESSAGES
  // ─────────────────────────────────────────────────────────────────────────
  Future<List<ChatMessage>> getPinnedMessages(int convId) async {
    final res = await _client.get('/conversations/$convId/messages/pinned');
    return (res.data['messages'] as List? ?? [])
        .map(
          (e) => ChatMessage.fromJson(
            e as Map<String, dynamic>,
            _currentUserId,
          ),
        )
        .toList();
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  REPORT
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> reportMessage(int convId, int msgId, String reason) async {
    await _client.post(
      '/conversations/$convId/messages/$msgId/report',
      data: {'reason': reason},
    );
  }

  Future<void> reportConversation(int convId, String reason) async {
    await _client.post(
      '/conversations/$convId/report',
      data: {'reason': reason},
    );
  }


  Future<List<SharedMediaItem>> getSharedMedia({
    required int conversationId,
    required String type, // 'media' | 'links' | 'docs'
  }) async {
    final res = await _client.get(
      '/conversations/$conversationId/shared-media',
      queryParameters: {'type': type},
    );

    final list = res.data['data'] as List? ?? [];
    return list
        .map((e) => SharedMediaItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // In your API client class:

  Future<String> uploadFile({
    required int convId,
    required List<int> bytes,
    required String filename,
    required String mime,
  }) async {
    final parts = mime.split('/');                          // 'image/jpeg' → ['image','jpeg']
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes.toList(),
        filename:    filename,
        contentType: DioMediaType(parts[0], parts[1]),      // ✅ no parse, no cast
      ),
    });
    final res = await _client.post(
      '/conversations/$convId/upload',
      data: formData,
    );
    return res.data['url'] as String;
  }

  // Future<void> sendMessage({
  //   required int convId,
  //   required String type,
  //   String? text,
  //   String? mediaUrl,
  //   String? fileName,
  //   int? fileSize,
  //   int? duration,
  // }) async {
  //   await _client.post(
  //     '/conversations/$convId/messages',
  //     data: {
  //       'type':      type,
  //       if (text     != null) 'text':      text,
  //       if (mediaUrl != null) 'media_url': mediaUrl,
  //       if (fileName != null) 'file_name': fileName,
  //       if (fileSize != null) 'file_size': fileSize,
  //       if (duration != null) 'duration':  duration,
  //     },
  //   );
  // }

}
