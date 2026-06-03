import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dummy_app/providers/reverb_service_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../models/models.dart';
import '../services/chat_api.dart';
import '../services/reverb_service.dart';
import 'auth_provider.dart';

// ─────────────────────────────────────────────
// STATE
// ─────────────────────────────────────────────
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
      activeConv: activeConv ?? this.activeConv,
      me: me ?? this.me,
      loadingConvs: loadingConvs ?? this.loadingConvs,
      loadingMsgs: loadingMsgs ?? this.loadingMsgs,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: nextCursor ?? this.nextCursor,
      typingStates: typingStates ?? this.typingStates,
    );
  }
}

// ─────────────────────────────────────────────
// PROVIDER
// ─────────────────────────────────────────────
final chatProvider = NotifierProvider<ChatNotifier, ChatState>(
  ChatNotifier.new,
);

// ─────────────────────────────────────────────
// NOTIFIER
// ─────────────────────────────────────────────
class ChatNotifier extends Notifier<ChatState> {
  late final ChatApi _api;
  late final ReverbService _reverb;

  bool _initialized = false;

  bool _iMeTyping = false;
  Timer? _myTypingTimer;

  final _typingTimers = <int, Timer>{};

  final _dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.laravelUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
    ),
  );

  @override
  ChatState build() {
    _api = ref.read(chatApiProvider);
    _reverb = ref.read(reverbServiceProvider);
    return const ChatState();
  }

  int get currentUserId => state.me?.id ?? _api.currentUserId;

  // ─────────────────────────────────────────────
  // INIT
  // ─────────────────────────────────────────────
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
      authEndpoint: '${AppConfig.laravelUrl}/api/broadcasting/auth',
      useTLS: AppConfig.reverbTLS,
    );
  }

  // ─────────────────────────────────────────────
  // CONVERSATIONS
  // ─────────────────────────────────────────────
  Future<void> loadConversations() async {

    state = state.copyWith(loadingConvs: true);

    try {
      final list = await _api.getConversations();
      state = state.copyWith(conversations: list);
    } catch (e) {
      debugPrint("loadConversations error: $e");
    }

    state = state.copyWith(loadingConvs: false);
  }

  // ─────────────────────────────────────────────
  // OPEN CHAT
  // ─────────────────────────────────────────────
  Future<void> openConversation(Conversation conv) async {
    state = state.copyWith(
      activeConv: conv,
      messages: [],
      hasMore: true,
      nextCursor: null,
    );

    await loadMessages();
  }

  // Future<void> openConversation(Conversation conv) async {
  //   state = state.copyWith(
  //     activeConv: conv,
  //     messages: [],
  //     hasMore: true,
  //     nextCursor: null,
  //   );
  //
  //   await _reverb.subscribeConversation(
  //     conversationId: conv.id,
  //     onMessage: _handleIncomingMessage,
  //     onMessageUpdated: _handleMessageUpdated,
  //     onMessageDeleted: (id) {},
  //     onMessageRead: (uid) {},
  //     onReactionAdded: (id, data) {},
  //     onTyping: _handleTyping,
  //   );
  //
  //   await loadMessages();
  // }

  // ─────────────────────────────────────────────
  // MESSAGES
  // ─────────────────────────────────────────────
  Future<void> loadMessages() async {
    if (state.activeConv == null || state.loadingMsgs || !state.hasMore) return;

    state = state.copyWith(loadingMsgs: true);

    try {
      final res = await _api.getMessages(
        state.activeConv!.id,
        cursor: state.nextCursor,
      );
      state = state.copyWith(
        messages: [...res['messages'], ...state.messages],
        nextCursor: res['next_cursor'],
        hasMore: res['has_more'],
        loadingMsgs: false,  // ← move inside try
      );
    } catch (e) {
      debugPrint("loadMessages error: $e");
      state = state.copyWith(loadingMsgs: false);  // ← always reset
    }
  }
  // Future<void> loadMessages() async {
  //   if (state.activeConv == null || state.loadingMsgs || !state.hasMore) return;
  //
  //   state = state.copyWith(loadingMsgs: true);
  //
  //   try {
  //     final res = await _api.getMessages(
  //       state.activeConv!.id,
  //       cursor: state.nextCursor,
  //     );
  //
  //     state = state.copyWith(
  //       messages: [...state.messages, ...res['messages']],
  //       nextCursor: res['next_cursor'],
  //       hasMore: res['has_more'],
  //     );
  //   } catch (e) {
  //     debugPrint("loadMessages error: $e");
  //   }
  //
  //   state = state.copyWith(loadingMsgs: false);
  // }

  // ─────────────────────────────────────────────
  // SEND MESSAGE
  // ─────────────────────────────────────────────
  Future<void> sendChatMessage(String text) async {
    final conv = state.activeConv;
    if (conv == null) return;

    final placeholder = ChatMessage.localPlaceholder(
      conversationId: conv.id,
      text: text,
      type: MessageType.text,
    );

    state = state.copyWith(messages: [placeholder, ...state.messages]);

    try {
      final sent = await _api.sendMessage(
        conversationId: conv.id,
        text: text,
      );

      state = state.copyWith(
        messages: state.messages.map((m) {
          return m == placeholder ? sent : m;
        }).toList(),
      );
    } catch (e) {
      debugPrint("send message error: $e");
    }
  }

  // ─────────────────────────────────────────────
  // 🔥 FIXED: TYPING (THIS FIXES YOUR ERROR)
  // ─────────────────────────────────────────────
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

  // ─────────────────────────────────────────────
  // WEBSOCKET HANDLERS
  // ─────────────────────────────────────────────
  void _handleIncomingMessage(dynamic raw) {
    final msg = ChatMessage.fromJson(raw, currentUserId);

    if (state.activeConv?.id == msg.conversationId) {
      state = state.copyWith(messages: [msg, ...state.messages]);
    }
  }

  void _handleMessageUpdated(dynamic raw) {}

  void _handleTyping(int userId, bool typing) {
    final map = Map<int, bool>.from(state.typingStates);

    map[userId] = typing;

    state = state.copyWith(typingStates: map);

    _typingTimers[userId]?.cancel();

    if (typing) {
      _typingTimers[userId] = Timer(
        const Duration(seconds: 4),
            () {
          map[userId] = false;
          state = state.copyWith(typingStates: Map.from(map));
        },
      );
    }
  }

  // ─────────────────────────────────────────────
  // CLOSE CHAT
  // ─────────────────────────────────────────────
  Future<void> closeConversation() async {
    state = state.copyWith(activeConv: null, messages: []);
  }
}