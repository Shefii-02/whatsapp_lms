import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:state_notifier/state_notifier.dart';
import 'package:uuid/uuid.dart';

import '../models/models.dart';
import '../services/database_service.dart';
import 'auth_provider.dart';
import 'service_providers.dart';

class MessagesNotifier extends StateNotifier<List<ChatMessage>> {
  final Ref ref;
  final String chatId;

  MessagesNotifier(this.ref, this.chatId) : super([]) {
    _init();
  }

  Future<void> _init() async {
    final cached =
    await DatabaseService.instance.getMessagesForChat(chatId);

    if (cached.isNotEmpty) {
      state = cached;
    }

    await fetchRemoteMessages();

    _listenToWebSockets();
  }

  Future<void> fetchRemoteMessages() async {
    try {
      final remote =
      await ref.read(apiServiceProvider).fetchMessages(chatId);

      for (final msg in remote) {
        await DatabaseService.instance.saveMessage(
          msg,
          chatId,
        );
      }

      state = await DatabaseService.instance
          .getMessagesForChat(chatId);
    } catch (_) {
      // Offline fallback
    }
  }

  void _listenToWebSockets() {
    final ws = ref.read(webSocketServiceProvider);

    ws.subscribe('private-chat.$chatId');

    ws.addListener((event, channel, data) {
      if (channel == 'private-chat.$chatId' &&
          event == 'MessageSent') {
        _handleIncomingMessageEvent(data);
      }
    });
  }

  Future<void> _handleIncomingMessageEvent(
      Map<String, dynamic> data,
      ) async {
    final messageId = data['id'].toString();

    final senderId = data['sender_id']?.toString();

    final myUser = ref.read(authProvider).user;

    if (senderId != null &&
        myUser != null &&
        senderId == myUser['id'].toString()) {
      return;
    }

    final text = data['text'] as String? ?? '';

    final typeStr = data['type'] as String? ?? 'text';

    final type = MessageType.values.firstWhere(
          (e) => e.name == typeStr,
      orElse: () => MessageType.text,
    );

    final incomingMsg = ChatMessage(
      id: messageId,
      text: text,
      isMe: false,
      time: DateTime.tryParse(
        data['created_at'] as String? ?? '',
      ) ??
          DateTime.now(),
      type: type,
      status: MessageStatus.read,
      fileName: data['file_name'] as String?,
      fileSize: data['file_size'] != null
          ? (data['file_size'] as num).toDouble()
          : null,
      localPath: data['file_path'] as String?,
    );

    await DatabaseService.instance.saveMessage(
      incomingMsg,
      chatId,
    );

    state = [...state, incomingMsg];
  }

  Future<void> sendMessage({
    required String text,
    required MessageType type,
    String? fileName,
    double? fileSize,
    String? localPath,
  }) async {
    final tempId = 'temp_${const Uuid().v4()}';

    final pendingMsg = ChatMessage(
      id: tempId,
      text: text,
      isMe: true,
      time: DateTime.now(),
      type: type,
      status: MessageStatus.sent,
      fileName: fileName,
      fileSize: fileSize,
      localPath: localPath,
    );

    await DatabaseService.instance.saveMessage(
      pendingMsg,
      chatId,
      isPending: true,
    );

    state = [...state, pendingMsg];

    try {
      final serverMsg =
      await ref.read(apiServiceProvider).sendMessage(
        chatId: chatId,
        text: text,
        type: type,
        fileName: fileName,
        fileSize: fileSize,
        localPath: localPath,
      );

      await DatabaseService.instance.updateMessageId(
        tempId,
        serverMsg.id,
        serverMsg.status,
      );

      state = state.map((msg) {
        if (msg.id == tempId) {
          return serverMsg;
        }
        return msg;
      }).toList();
    } catch (_) {
      // Keep pending, SyncService will retry
    }
  }

  Future<void> reloadLocalState() async {
    state = await DatabaseService.instance
        .getMessagesForChat(chatId);
  }

  Future<void> clearMessages() async {
    state = [];
  }
}

final messageProvider = StateNotifierProvider.family<
    MessagesNotifier,
    List<ChatMessage>,
    String>((ref, chatId) {
  return MessagesNotifier(ref, chatId);
});