// lib/providers/chat_provider.dart
import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'reverb_service_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../config/app_config.dart';
import '../models/models.dart';
import '../services/chat_api.dart';
import '../services/reverb_service.dart';
import 'auth_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  STATE
// ─────────────────────────────────────────────────────────────────────────────
@immutable
class ChatState {
  final List<Conversation> conversations;
  final List<ChatMessage> messages;
  final Conversation? activeConv;
  final ChatUser? me;

  final bool loadingConvs;
  final bool loadingMsgs;
  final bool hasMore;
  final String? nextCursor;

  final Map<int, bool> typingStates;

  const ChatState({
    this.conversations = const [],
    this.messages = const [],
    this.activeConv,
    this.me,
    this.loadingConvs = false,
    this.loadingMsgs = false,
    this.hasMore = true,
    this.nextCursor,
    this.typingStates = const {},
  });

  ChatState copyWith({
    List<Conversation>? conversations,
    List<ChatMessage>? messages,
    Conversation? activeConv,
    // FIX: allow explicitly clearing activeConv to null via a sentinel
    bool clearActiveConv = false,
    ChatUser? me,
    bool? loadingConvs,
    bool? loadingMsgs,
    bool? hasMore,
    String? nextCursor,
    Map<int, bool>? typingStates,
  }) {
    return ChatState(
      conversations: conversations ?? this.conversations,
      messages: messages ?? this.messages,
      // FIX: clearActiveConv flag lets callers set activeConv to null
      // without the null-coalescing operator hiding the intent
      activeConv: clearActiveConv ? null : (activeConv ?? this.activeConv),
      me: me ?? this.me,
      loadingConvs: loadingConvs ?? this.loadingConvs,
      loadingMsgs: loadingMsgs ?? this.loadingMsgs,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: nextCursor ?? this.nextCursor,
      typingStates: typingStates ?? this.typingStates,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  PROVIDER
// ─────────────────────────────────────────────────────────────────────────────
final chatProvider = NotifierProvider<ChatNotifier, ChatState>(
  ChatNotifier.new,
);

// ─────────────────────────────────────────────────────────────────────────────
//  NOTIFIER
// ─────────────────────────────────────────────────────────────────────────────
class ChatNotifier extends Notifier<ChatState> {
  late final ChatApi _api;
  late final ReverbService _reverb;

  bool _initialized = false;
  bool _iMeTyping = false;
  Timer? _myTypingTimer;
  final _typingTimers = <int, Timer>{};

  @override
  ChatState build() {
    _api = ref.read(chatApiProvider);
    _reverb = ref.read(reverbServiceProvider);

    ref.onDispose(() {
      _myTypingTimer?.cancel();
      for (final timer in _typingTimers.values) {
        timer.cancel();
      }
      _reverb.disconnect();
    });

    return const ChatState();
  }

  int get currentUserId => state.me?.id ?? _api.currentUserId;

  // ─────────────────────────────────────────────────────────────────────────
  //  INIT
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    await _api.init();

    final auth = ref.read(authProvider);
    if (auth.user != null) {
      final me = ChatUser.fromJson(auth.user!);
      _api.setCurrentUser(me.id);
      state = state.copyWith(me: me);
    }

    if (state.me == null) return;

    await _reverb.connect(
      appKey: AppConfig.reverbKey,
      host: AppConfig.reverbHost,
      port: AppConfig.reverbPort,
      // FIX: authEndpoint is now properly stored inside ReverbService.connect()
      authEndpoint: '${AppConfig.laravelUrl}/api/broadcasting/auth',
      useTLS: AppConfig.reverbTLS,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  CONVERSATIONS
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> loadConversations() async {
    state = state.copyWith(loadingConvs: true);
    try {
      final list = await _api.getConversations();
      state = state.copyWith(conversations: list);
    } catch (e) {
      debugPrint('loadConversations error: $e');
    }
    state = state.copyWith(loadingConvs: false);
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  OPEN / CLOSE CHAT
  // ─────────────────────────────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────────
//  PATCH: replace these two methods in chat_provider.dart
// ─────────────────────────────────────────────────────────────────────────────

  Future<void> closeConversation() async {
    if (state.activeConv != null) {
      await _reverb.unsubscribeConversation(state.activeConv!.id);
    }
    // FIX: reset hasMore + cursor on close so next open starts fresh
    state = state.copyWith(
      clearActiveConv: true,
      messages: [],
      hasMore: true,
      nextCursor: null,
    );
  }

  Future<void> openConversation(Conversation conv) async {
    // If same conversation is already open and has messages, do nothing.
    // This prevents reload on hot-restart / widget rebuild.
    if (state.activeConv?.id == conv.id && state.messages.isNotEmpty) return;

    if (state.activeConv != null && state.activeConv!.id != conv.id) {
      await _reverb.unsubscribeConversation(state.activeConv!.id);
    }

    // FIX: always reset pagination state before loading
    // Reset everything including cursor
    state = state.copyWith(
      activeConv: conv,
      messages: [],
      hasMore: true,
      nextCursor: null,
      loadingMsgs: false,
    );

    await _reverb.subscribeConversation(
      conversationId: conv.id,
      onMessage: _handleIncomingMessage,
      onMessageUpdated: _handleMessageUpdated,
      onMessageDeleted: (msgId) {
        state = state.copyWith(
          messages: state.messages.map((m) {
            if (m.id != msgId) return m;
            return m.copyWith(isDeleted: true); // ✅ copyWith sets type=deleted automatically
          }).toList(),
        );
      },
      // onMessageDeleted: (msgId) {
      //   state = state.copyWith(
      //     messages: state.messages.map((m) {
      //       if (m.id == msgId) return m.copyWith(isDeleted: true);
      //       return m;
      //
      //     }).toList(),
      //   );
      // },
      onMessageRead: (msgId) {},
      onReactionAdded: (msgId, reactions) {
        final parsed = (reactions as List)
            .map((r) => MessageReaction.fromJson(r as Map<String, dynamic>))
            .toList();
        state = state.copyWith(
          messages: state.messages.map((m) {
            if (m.id == msgId) return m.copyWith(reactions: parsed);
            return m;
          }).toList(),
        );
      },
      onTyping: _handleTyping,
    );
    await loadMessages(reset: true);
  }

  Future<void> loadMessages(
      {String? cursorOverride, bool reset = false}) async {
    final convId = state.activeConv?.id;
    if (convId == null || state.loadingMsgs || !state.hasMore) return;

    final cursor = reset ? null : (cursorOverride ?? state.nextCursor);

    state = state.copyWith(loadingMsgs: true);
    try {
      final res = await _api.getMessages(convId, cursor: cursor);

      if (state.activeConv?.id != convId) return;

      state = state.copyWith(
        messages: [...state.messages, ...res['messages']],
        nextCursor: res['next_cursor'],
        hasMore: res['has_more'],
        loadingMsgs: false,
      );
    } catch (e) {
      debugPrint('loadMessages error: $e');
      state = state.copyWith(loadingMsgs: false);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  SEND TEXT MESSAGE
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> sendChatMessage(
    String text, {
    ChatMessage? replyTo,
  }) async {
    final conv = state.activeConv;
    if (conv == null) return;

    final placeholder = ChatMessage.localPlaceholder(
      conversationId: conv.id,
      text: text,
      type: MessageType.text,
      replyTo: replyTo,
    );

    state = state.copyWith(messages: [placeholder, ...state.messages]);

    try {
      final sent = await _api.sendMessage(
        conversationId: conv.id,
        text: text,
        replyToId: replyTo?.id,
      );

      state = state.copyWith(
        messages:
            state.messages.map((m) => m == placeholder ? sent : m).toList(),
      );

      // Update conversation list preview
      final convs = state.conversations.map((c) {
        if (c.id != conv.id) return c;
        return c.copyWith(
          lastMessage: sent,
          lastMsg: sent.text,
          updatedAt: DateTime.now(),
        );
      }).toList();

      state = state.copyWith(conversations: convs);
    } catch (e) {
      debugPrint('sendChatMessage error: $e');
      state = state.copyWith(
        messages: state.messages.map((m) {
          if (m == placeholder) return m.copyWith(status: MessageStatus.failed);
          return m;
        }).toList(),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  SEND MEDIA / FILE MESSAGE
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> sendFileMessage(
    File file,
    MessageType type, {
    String text = '',
    ChatMessage? replyTo,
  }) async {
    final conv = state.activeConv;
    if (conv == null) return;

    final placeholder = ChatMessage.localPlaceholder(
      conversationId: conv.id,
      text: text,
      type: type,
      replyTo: replyTo,
    );

    state = state.copyWith(messages: [placeholder, ...state.messages]);

    try {
      final sent = await _api.sendMessage(
        conversationId: conv.id,
        text: text,
        type: type,
        replyToId: replyTo?.id,
        file: file,
      );
      state = state.copyWith(
        messages:
            state.messages.map((m) => m == placeholder ? sent : m).toList(),
      );
    } catch (e) {
      debugPrint('sendFileMessage error: $e');
      state = state.copyWith(
        messages: state.messages.map((m) {
          if (m == placeholder) return m.copyWith(status: MessageStatus.failed);
          return m;
        }).toList(),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  DELETE MESSAGE
  // ─────────────────────────────────────────────────────────────────────────
  // In chat_provider.dart — replace deleteMessage:
  // Future<void> deleteMessage(int msgId, {bool forEveryone = false}) async {
  //   forEveryone = true;
  //   final conv = state.activeConv;
  //   if (conv == null) return;
  //
  //   final oldMessages = List<ChatMessage>.from(state.messages);
  //
  //   // ✅ Mark as deleted (shows "This message was deleted" bubble)
  //   //    instead of removing from list entirely
  //   state = state.copyWith(
  //     messages: state.messages.map((m) {
  //       if (m.id != msgId) return m;
  //       return m.copyWith(isDeleted: true);   // keeps bubble, changes type to deleted
  //     }).toList(),
  //   );
  //
  //   try {
  //     await _api.deleteMessage(conv.id, msgId, forEveryone: forEveryone);
  //   } catch (e) {
  //     debugPrint('deleteMessage error: $e');
  //     state = state.copyWith(messages: oldMessages); // rollback
  //   }
  // }
  // ── deleteMessage — mark as deleted, don't remove ────────────────────────
  Future<void> deleteMessage(int msgId, {bool forEveryone = false}) async {
    forEveryone = true;
    final conv = state.activeConv;
    if (conv == null) return;

    final oldMessages = List<ChatMessage>.from(state.messages);

    // ✅ Mark as deleted instead of removing — shows "This message was deleted"
    state = state.copyWith(
      messages: state.messages.map((m) {
        if (m.id != msgId) return m;
        return m.copyWith(isDeleted: true); // copyWith must set type=deleted
      }).toList(),
    );

    try {
      await _api.deleteMessage(conv.id, msgId, forEveryone: forEveryone);
    } catch (e) {
      debugPrint('deleteMessage error: $e');
      state = state.copyWith(messages: oldMessages);
    }
  }

  // In chat_provider.dart
  Future<void> sendVoiceMessage(String filePath, int durationSecs) async {
    final conv = state.activeConv;
    if (conv == null) return;

    final placeholder = ChatMessage.localPlaceholder(
      conversationId: conv.id,
      text: '',
      type: MessageType.voice,
    );
    state = state.copyWith(messages: [placeholder, ...state.messages]);

    try {
      final ioFile = File(filePath);
      final sent = await _api.sendMessage(
        conversationId: conv.id,
        text: '',
        type: MessageType.voice, // ✅ maps to 'voice' via apiValue
        file: ioFile, // ✅ your existing file upload logic
        duration: durationSecs,
      );
      state = state.copyWith(
        messages:
            state.messages.map((m) => m == placeholder ? sent : m).toList(),
      );
      // ✅ clean up temp recording file after successful send
      try {
        await ioFile.delete();
      } catch (_) {}
    } catch (e) {
      debugPrint('sendVoiceMessage error: $e');
      state = state.copyWith(
        messages: state.messages
            .map((m) =>
                m == placeholder ? m.copyWith(status: MessageStatus.failed) : m)
            .toList(),
      );
    }
  }

  // Future<void> deleteMessage(
  //   int msgId, {
  //   bool forEveryone = false,
  // }) async {
  //   forEveryone = true;
  //   final conv = state.activeConv;
  //   if (conv == null) return;
  //
  //   // // backup for rollback
  //   final oldMessages = List<ChatMessage>.from(state.messages);
  //
  //   // remove instantly
  //   state = state.copyWith(
  //     messages: state.messages.where((m) => m.id != msgId).toList(),
  //   );
  //   //
  //   try {
  //     await _api.deleteMessage(
  //       conv.id,
  //       msgId,
  //       forEveryone: forEveryone,
  //     );
  //   } catch (e) {
  //     debugPrint('deleteMessage error: $e');
  //   //
  //   //   // restore if api fails
  //     state = state.copyWith(
  //       messages: oldMessages,
  //     );
  //   }
  // }

  // ─────────────────────────────────────────────────────────────────────────
  //  REACTIONS
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> sendReaction(int msgId, String emoji) async {
    final conv = state.activeConv;
    if (conv == null) return;

    state = state.copyWith(
      messages: state.messages.map((m) {
        if (m.id != msgId) return m;
        final existing = List<MessageReaction>.from(m.reactions);
        existing.removeWhere((r) => r.userId == currentUserId);
        existing.add(MessageReaction(
          userId: currentUserId,
          userName: state.me?.name ?? '',
          emoji: emoji,
        ));
        return m.copyWith(reactions: existing);
      }).toList(),
    );

    try {
      await _api.addReaction(conv.id, msgId, emoji);
    } catch (e) {
      debugPrint('sendReaction error: $e');
    }
  }

  Future<void> removeReaction(int msgId) async {
    final conv = state.activeConv;
    if (conv == null) return;

    state = state.copyWith(
      messages: state.messages.map((m) {
        if (m.id != msgId) return m;
        final existing = List<MessageReaction>.from(m.reactions)
          ..removeWhere((r) => r.userId == currentUserId);
        return m.copyWith(reactions: existing);
      }).toList(),
    );

    try {
      await _api.removeReaction(conv.id, msgId);
    } catch (e) {
      debugPrint('removeReaction error: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  PIN / UNPIN MESSAGE
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> togglePinMessage(int msgId) async {
    final conv = state.activeConv;
    if (conv == null) return;

    final msg = state.messages.firstWhere(
      (m) => m.id == msgId,
      orElse: () => throw Exception('Message not found'),
    );

    final newPinned = !msg.isPinned;

    // FIX: was setting isPinned: m.id == msgId which silently unpinned every
    // other message. Now only the target message is toggled.
    state = state.copyWith(
      messages: state.messages.map((m) {
        if (m.id != msgId) return m;
        return m.copyWith(isPinned: newPinned);
      }).toList(),
    );

    try {
      await _api.togglePinMessage(conv.id, msgId);
    } catch (e) {
      debugPrint('togglePinMessage error: $e');
      // Rollback
      state = state.copyWith(
        messages: state.messages
            .map((m) => m.id == msgId ? m.copyWith(isPinned: !newPinned) : m)
            .toList(),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  FORWARD MESSAGE
  // ─────────────────────────────────────────────────────────────────────────
  // Future<void> forwardMessage(ChatMessage msg, int targetConvId) async {
  //   try {
  //     await _api.sendMessage(
  //       conversationId: targetConvId,
  //       text: msg.text,
  //       type: msg.type == MessageType.deleted ? MessageType.text : msg.type,
  //     );
  //   } catch (e) {
  //     debugPrint('forwardMessage error: $e');
  //   }
  // }
  Future<void> forwardMessage(ChatMessage msg, int targetConvId) async {
    try {
      await _api.sendMessage(
        conversationId: targetConvId,
        text: msg.text,
        type: msg.type == MessageType.deleted ? MessageType.text : msg.type,
      );
    } catch (e) {
      debugPrint('forwardMessage error: $e');
    }
  }

// ── Add this ──────────────────────────────────────────────────
  Future<void> forwardMessageToMany(
    ChatMessage msg,
    List<int> targetConvIds,
  ) async {
    await Future.wait(
      targetConvIds.map(
        (id) => _api.sendMessage(
          conversationId: id,
          text: msg.text,
          type: msg.type == MessageType.deleted ? MessageType.text : msg.type,
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  PINNED MESSAGES — fetch from API
  // ─────────────────────────────────────────────────────────────────────────
  Future<List<ChatMessage>> fetchPinnedMessages() async {
    final conv = state.activeConv;
    if (conv == null) return [];
    try {
      return await _api.getPinnedMessages(conv.id);
    } catch (e) {
      debugPrint('fetchPinnedMessages error: $e');
      return state.messages.where((m) => m.isPinned).toList();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  REPORT MESSAGE
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> reportMessage(int msgId, String reason) async {
    final conv = state.activeConv;
    if (conv == null) return;
    try {
      await _api.reportMessage(conv.id, msgId, reason);
    } catch (e) {
      debugPrint('reportMessage error: $e');
    }
  }

  Future<void> reportConversation(int convId, String reason) async {
    try {
      await _api.reportConversation(convId, reason);
    } catch (e) {
      debugPrint('reportConversation error: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  MUTE / UNMUTE
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> toggleMute(int convId) async {
    try {
      await _api.toggleMute(convId);

      // FIX: was directly mutating c.isMuted on the list objects and
      // state.activeConv — direct mutation bypasses Riverpod change detection.
      // Now we rebuild each object immutably with copyWith.
      final updatedConversations = state.conversations.map((c) {
        if (c.id != convId) return c;
        return c.copyWith(isMuted: !c.isMuted);
      }).toList();

      final updatedActive = state.activeConv?.id == convId
          ? state.activeConv!.copyWith(isMuted: !state.activeConv!.isMuted)
          : state.activeConv;

      state = state.copyWith(
        conversations: updatedConversations,
        activeConv: updatedActive,
      );
    } catch (e) {
      debugPrint('toggleMute error: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  LEAVE GROUP
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> leaveGroup(int convId) async {
    try {
      await _reverb.unsubscribeConversation(convId);
      await _api.leaveGroup(convId);

      state = state.copyWith(
        conversations:
            state.conversations.where((c) => c.id != convId).toList(),
        clearActiveConv: true,
        messages: [],
      );
      print('left processing done ');
    } catch (e) {
      debugPrint('leaveGroup error: $e');
    }
  }

  Future<void> deleteConversation(int convId) async {
    try {
      await _reverb.unsubscribeConversation(convId);
      await _api.leaveGroup(convId);

      state = state.copyWith(
        conversations:
            state.conversations.where((c) => c.id != convId).toList(),
        clearActiveConv: true,
        messages: [],
      );
      print('delete Conversation processing done ');
    } catch (e) {
      debugPrint('delete Conversation error: $e');
    }
  }

  Future<void> togglePinConversation(int conId) async {
    final conv = state.conversations.firstWhere(
      (c) => c.id == conId,
      orElse: () => throw Exception('Conversation not found'),
    );

    final newPinned = !conv.isPinned;

    // optimistic update
    state = state.copyWith(
      conversations: state.conversations.map((c) {
        if (c.id != conId) return c;
        return c.copyWith(isPinned: newPinned);
      }).toList(),
    );

    try {
      await _api.togglePinConversation(conId);
    } catch (e) {
      debugPrint('togglePinConversation error: $e');

      // rollback
      state = state.copyWith(
        conversations: state.conversations.map((c) {
          if (c.id != conId) return c;
          return c.copyWith(isPinned: !newPinned);
        }).toList(),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  TYPING
  // ─────────────────────────────────────────────────────────────────────────
  void setUserTyping(bool typing) {
    final conv = state.activeConv;
    if (conv == null) return;
    if (_iMeTyping == typing) return;

    _iMeTyping = typing;
    _api.sendTyping(conv.id, typing);
    _myTypingTimer?.cancel();

    if (typing) {
      _myTypingTimer = Timer(
        const Duration(seconds: 3),
        () => setUserTyping(false),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  WEBSOCKET HANDLERS
  // ─────────────────────────────────────────────────────────────────────────
  // ── _handleIncomingMessage — fix duplicate detection ─────────────────────
  void _handleIncomingMessage(dynamic raw) {
    final msg = ChatMessage.fromJson(raw, currentUserId);
    if (state.activeConv?.id != msg.conversationId) return;

    // ✅ If real message with this id already exists → skip (true duplicate)
    if (state.messages.any((m) => m.id == msg.id)) return;

    // ✅ Find and replace a matching placeholder (id == 0, same type)
    // Covers the race where websocket fires before API response returns
    final placeholderIndex = state.messages.indexWhere(
      (m) =>
          m.id == 0 &&
          m.type == msg.type &&
          m.conversationId == msg.conversationId &&
          msg.isMe, // only replace MY own placeholders
    );

    if (placeholderIndex != -1) {
      // Replace placeholder in-place, preserving order
      final updated = List<ChatMessage>.from(state.messages);
      updated[placeholderIndex] = msg;
      state = state.copyWith(messages: updated);
      return;
    }

    // New message from someone else — prepend
    state = state.copyWith(messages: [msg, ...state.messages]);
  }
  // void _handleIncomingMessage(dynamic raw) {
  //   final msg = ChatMessage.fromJson(raw, currentUserId);
  //
  //   if (state.activeConv?.id != msg.conversationId) return;
  //
  //   final exists = state.messages.any((m) => m.id == msg.id);
  //   if (exists) return;
  //
  //   state = state.copyWith(messages: [msg, ...state.messages]);
  // }

  void _handleMessageUpdated(dynamic raw) {
    final updated = ChatMessage.fromJson(raw, currentUserId);

    state = state.copyWith(
      messages: state.messages.map((m) {
        // FIX: was applying isPinned update to every message incorrectly.
        // Now only the matching message is replaced in full.
        if (m.id != updated.id) return m;
        return updated;
      }).toList(),
    );
  }

  void _handleTyping(int userId, bool typing) {
    final map = Map<int, bool>.from(state.typingStates);
    map[userId] = typing;
    state = state.copyWith(typingStates: map);

    _typingTimers[userId]?.cancel();
    if (typing) {
      _typingTimers[userId] = Timer(const Duration(seconds: 4), () {
        map[userId] = false;
        state = state.copyWith(typingStates: Map.from(map));
      });
    }
  }

  // ── Image (from gallery or camera) ───────────────────────────────────────
  Future<void> sendImageMessage(XFile file) async {
    final conv = state.activeConv;
    if (conv == null) return;

    final placeholder = ChatMessage.localPlaceholder(
      conversationId: conv.id,
      text: '',
      type: MessageType.image,
    );
    state = state.copyWith(messages: [placeholder, ...state.messages]);

    try {
      final ioFile = File(file.path);
      final sent = await _api.sendMessage(
        conversationId: conv.id,
        text: '',
        type: MessageType.image,
        file: ioFile,
      );
      state = state.copyWith(
        messages:
            state.messages.map((m) => m == placeholder ? sent : m).toList(),
      );
    } catch (e) {
      debugPrint('sendImageMessage error: $e');
      state = state.copyWith(
        messages: state.messages
            .map((m) =>
                m == placeholder ? m.copyWith(status: MessageStatus.failed) : m)
            .toList(),
      );
    }
  }

// ── Video ─────────────────────────────────────────────────────────────────
  Future<void> sendVideoMessage(XFile file) async {
    final conv = state.activeConv;
    if (conv == null) return;

    final placeholder = ChatMessage.localPlaceholder(
      conversationId: conv.id,
      text: '',
      type: MessageType.video,
    );
    state = state.copyWith(messages: [placeholder, ...state.messages]);

    try {
      final ioFile = File(file.path);
      final sent = await _api.sendMessage(
        conversationId: conv.id,
        text: '',
        type: MessageType.video,
        file: ioFile,
      );
      state = state.copyWith(
        messages:
            state.messages.map((m) => m == placeholder ? sent : m).toList(),
      );
    } catch (e) {
      debugPrint('sendVideoMessage error: $e');
      state = state.copyWith(
        messages: state.messages
            .map((m) =>
                m == placeholder ? m.copyWith(status: MessageStatus.failed) : m)
            .toList(),
      );
    }
  }

// ── Document / Audio (PlatformFile) ──────────────────────────────────────
  Future<void> sendPlatformFileMessage(
      PlatformFile file, MessageType type) async {
    final conv = state.activeConv;
    if (conv == null) return;

    final placeholder = ChatMessage.localPlaceholder(
      conversationId: conv.id,
      text: file.name,
      type: type,
    );
    state = state.copyWith(messages: [placeholder, ...state.messages]);

    try {
      // PlatformFile gives a path on mobile, bytes on web
      final ioFile = File(file.path!);
      final sent = await _api.sendMessage(
        conversationId: conv.id,
        text: file.name,
        type: type,
        file: ioFile,
      );
      state = state.copyWith(
        messages:
            state.messages.map((m) => m == placeholder ? sent : m).toList(),
      );
    } catch (e) {
      debugPrint('sendPlatformFileMessage error: $e');
      state = state.copyWith(
        messages: state.messages
            .map((m) =>
                m == placeholder ? m.copyWith(status: MessageStatus.failed) : m)
            .toList(),
      );
    }
  }
}
