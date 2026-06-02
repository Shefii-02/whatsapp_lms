import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../services/database_service.dart';
import 'auth_provider.dart';
import 'service_providers.dart';

class ChatsNotifier extends Notifier<List<Chat>> {
  @override
  List<Chat> build() {
    _init();
    return [];
  }

  Future<void> _init() async {
    // Load cached chats
    final cached = await DatabaseService.instance.getChats();

    if (cached.isNotEmpty) {
      state = cached;
    }

    // Load latest chats
    await fetchRemoteChats();

    // Start websocket listener
    _listenToWebSockets();
  }

  Future<void> fetchRemoteChats() async {
    try {
      final remote =
      await ref.read(apiServiceProvider).fetchChats();

      await DatabaseService.instance.saveChats(remote);

      state = remote;
    } catch (_) {
      // Offline mode
    }
  }

  void _listenToWebSockets() {
    final auth = ref.read(authProvider);

    if (!auth.isAuthenticated || auth.user == null) {
      return;
    }

    final userId = auth.user!['id'].toString();

    final ws = ref.read(webSocketServiceProvider);

    ws.subscribe('private-user.$userId');

    ws.addListener((event, channel, data) {
      if (channel == 'private-user.$userId' &&
          event == 'ChatUpdated') {
        _handleChatUpdateEvent(data);
      }
    });
  }

  Future<void> _handleChatUpdateEvent(
      Map<String, dynamic> data,
      ) async {
    final chatId = data['chat_id'].toString();
    final lastMessage = data['last_message'] as String;

    final timeStr = data['updated_at'] as String;

    final time =
        DateTime.tryParse(timeStr) ?? DateTime.now();

    state = state.map((chat) {
      if (chat.id == chatId) {
        return Chat(
          id: chat.id,
          name: chat.name,
          avatar: chat.avatar,
          lastMessage: lastMessage,
          time: time,
          unread: chat.unread + 1,
          isOnline: chat.isOnline,
          isMuted: chat.isMuted,
          isTyping: chat.isTyping,
          isPinned: chat.isPinned,
          isGroup: chat.isGroup,
          isDeleted: chat.isDeleted,
        );
      }

      return chat;
    }).toList();

    await DatabaseService.instance.saveChats(state);
  }

  Future<void> refresh() async {
    await fetchRemoteChats();
  }

  Future<void> clear() async {
    state = [];
  }
}

final chatsProvider =
NotifierProvider<ChatsNotifier, List<Chat>>(
  ChatsNotifier.new,
);