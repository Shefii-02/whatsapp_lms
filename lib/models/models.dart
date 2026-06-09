// lib/models/models.dart
import 'dart:convert';
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Enums
// ─────────────────────────────────────────────────────────────────────────────
enum MessageType { text, image, video, audio, voice, file, link, deleted }

enum MessageStatus { sending, sent, delivered, read, failed }

extension MessageTypeX on MessageType {
  static MessageType fromString(String s) {
    switch (s) {
      case 'image':
        return MessageType.image;
      case 'video':
        return MessageType.video;
      case 'audio':
        return MessageType.audio;
      case 'voice':
        return MessageType.voice;
      case 'file':
        return MessageType.file;
      case 'link':
        return MessageType.link;
      case 'deleted':
        return MessageType.deleted;
      default:
        return MessageType.text;
    }
  }

  String get apiValue => this == MessageType.deleted ? 'text' : name;
}

// ─────────────────────────────────────────────────────────────────────────────
//  MessageReaction
// ─────────────────────────────────────────────────────────────────────────────
class MessageReaction {
  final int userId;
  final String userName;
  final String emoji;

  const MessageReaction({
    required this.userId,
    required this.userName,
    required this.emoji,
  });

  factory MessageReaction.fromJson(Map<String, dynamic> j) => MessageReaction(
        userId: j['user_id'] ?? 0,
        userName: j['user_name'] ?? '',
        emoji: j['reaction'] ?? '',
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  ChatUser
// ─────────────────────────────────────────────────────────────────────────────
class ChatUser {
  final int id;
  final String name;
  final String? avatar;
  final String? email;
  final bool online;
  final DateTime? lastSeen;

  const ChatUser({
    required this.id,
    required this.name,
    this.avatar,
    this.email,
    this.online = false,
    this.lastSeen,
  });

  factory ChatUser.fromJson(Map<String, dynamic> j) => ChatUser(
        id: j['id'] ?? 0,
        name: j['name'] ?? '',
        avatar: j['avatar'],
        email: j['email'],
        online: j['online'] == true,
        lastSeen:
            j['last_seen'] != null ? DateTime.tryParse(j['last_seen']) : null,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  ChatMessage
// ─────────────────────────────────────────────────────────────────────────────
class ChatMessage {
  final int id;
  final int conversationId;
  final int senderId;
  final String senderName;
  final String text;
  final MessageType type;
  final DateTime time;
  final bool isMe;
  final MessageStatus status;
  final List<MessageReaction> reactions;
  final ChatMessage? replyTo;
  final String? mediaUrl;
  final int? fileSize;
  final String? fileName;
  final int? duration;

  final String? reaction;
  final bool isDeleted;
  final bool isPinned;
  final String? linkTitle;
  final String? linkUrl;
  final String? localPath;
  final int? audioDuration;
  final List<double>? audioWave;

  // FIX: replyToId stores the raw int/string ID when the API only returns
  // an ID (not a nested object) so we can lazy-load if needed
  final int? replyToId;

  const ChatMessage({
    required this.id,
    this.conversationId = 0,
    this.senderId = 0,
    this.senderName = '',
    required this.text,
    required this.type,
    required this.time,
    required this.isMe,
    required this.status,
    this.reactions = const [],
    this.replyTo,
    this.mediaUrl,
    this.fileSize,
    this.fileName,
    this.duration,
    this.reaction,
    this.isDeleted = false,
    this.isPinned = false,
    this.linkTitle,
    this.linkUrl,
    this.localPath,
    this.audioDuration,
    this.audioWave,
    this.replyToId,
  });

  // ── Primary factory used by chat_api.dart ─────────────────────────────────
  factory ChatMessage.fromJson(Map<String, dynamic> json, int currentUserId) {
    final metaRaw = json['media_meta'];
    Map<String, dynamic>? parsedMeta;
    if (metaRaw != null) {
      parsedMeta = metaRaw is String
          ? jsonDecode(metaRaw) as Map<String, dynamic>
          : Map<String, dynamic>.from(metaRaw as Map);
    }

    // Sender name lives in the nested sender object, not top-level
    final sender = json['sender'] as Map<String, dynamic>?;
    final senderName = sender?['name'] as String? ?? '';

    // FIX: the API sends reply_to as a plain int message-ID, NOT a nested
    // object. Trying to cast it to Map caused:
    //   "type 'int' is not a subtype of type 'Map<dynamic, dynamic>'"
    // We store the ID in replyToId; full replyTo object only parsed when
    // the API actually returns a nested map (e.g. from the messages endpoint).
    final replyToRaw = json['reply_to'] ?? json['reply_to_message'];

    ChatMessage? replyToMsg;
    int? replyToId;

    if (replyToRaw is Map) {
      // Full nested object — parse it
      replyToMsg = ChatMessage.fromJson(
        Map<String, dynamic>.from(replyToRaw),
        currentUserId,
      );
    } else if (replyToRaw is int) {
      // Just an ID — store for later resolution
      replyToId = replyToRaw;
    } else if (replyToRaw is String) {
      replyToId = int.tryParse(replyToRaw);
    }

    return ChatMessage(
      id: json['id'] ?? 0,
      conversationId: json['conversation_id'] ?? 0,
      senderId: json['sender_id'] ?? 0,
      senderName: senderName,
      text: json['message'] ?? json['text'] ?? '',
      type: MessageTypeX.fromString(json['type'] ?? 'text'),
      reactions: (json['reactions'] as List?)
              ?.map((e) => MessageReaction.fromJson(
                    Map<String, dynamic>.from(e),
                  ))
              .toList() ??
          const [],
      replyTo: replyToMsg,
      replyToId: replyToId,
      mediaUrl: json['media_url'],
      fileSize: parsedMeta?['size'],
      fileName: parsedMeta?['file_name'],
      duration: parsedMeta?['duration'],
      isMe: (json['sender_id'] ?? 0) == currentUserId,
      time: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      status: MessageStatus.sent,
      isDeleted: json['is_deleted'] == true,
      isPinned: json['is_pinned'] == true,
    );
  }

  // ── Legacy factory (kept for backward compat) ─────────────────────────────
  factory ChatMessage.fromApiJson(Map<String, dynamic> json) {
    final typeStr = json['type'] as String? ?? 'text';
    final statusStr = json['status'] as String? ?? 'sent';

    final replyToRaw = json['reply_to'] ?? json['reply_to_message'];
    ChatMessage? replyToMsg;
    int? replyToId;

    if (replyToRaw is Map) {
      replyToMsg =
          ChatMessage.fromApiJson(Map<String, dynamic>.from(replyToRaw));
    } else if (replyToRaw is int) {
      replyToId = replyToRaw;
    } else if (replyToRaw is String) {
      replyToId = int.tryParse(replyToRaw);
    }

    final isDeleted = json['is_deleted'] == true || json['is_deleted'] == 1;

    return ChatMessage(
      id: int.tryParse(json['id'].toString()) ?? 0,
      conversationId:
          int.tryParse(json['conversation_id']?.toString() ?? '0') ?? 0,
      senderId: int.tryParse(json['sender_id']?.toString() ?? '0') ?? 0,
      text: json['text'] ?? json['message'] ?? '',
      // type: MessageTypeX.fromString(typeStr),
      type:           isDeleted
          ? MessageType.deleted
          : MessageTypeX.fromString(json['type'] ?? 'text'),
      status: MessageStatus.values.firstWhere(
        (e) => e.name == statusStr,
        orElse: () => MessageStatus.sent,
      ),
      time: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      isMe: json['is_me'] == true,
      isDeleted: json['is_deleted'] == true,
      isPinned: json['is_pinned'] == true,
      mediaUrl: json['media_url'],
      fileName: json['file_name'],
      fileSize:
          json['file_size'] != null ? (json['file_size'] as num).toInt() : null,
      duration:
          json['duration'] != null ? (json['duration'] as num).toInt() : null,
      linkTitle: json['message'],
      linkUrl: json['media_url'],
      localPath: json['file_path'],
      audioDuration: json['audio_duration'],
      reaction: json['reaction'],
      replyToId: replyToId,
      replyTo: replyToMsg,
      reactions: json['reactions'] is List
          ? (json['reactions'] as List)
              .map(
                  (e) => MessageReaction.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
    );
  }

  // ── Local placeholder while sending ──────────────────────────────────────
  factory ChatMessage.localPlaceholder({
    required int conversationId,
    required String text,
    required MessageType type,
    ChatMessage? replyTo,
  }) {
    return ChatMessage(
      id:             0,
      conversationId: conversationId,
      senderId: 0,
      text: text,
      type: type,
      time: DateTime.now(),
      isMe: true,
      status: MessageStatus.sending,
      replyTo: replyTo,
    );
  }

  // ── copyWith ──────────────────────────────────────────────────────────────
  // ChatMessage copyWith({
  //   MessageStatus? status,
  //   List<MessageReaction>? reactions,
  //   bool? isDeleted,
  //   bool? isPinned,
  //   String? reaction,
  //   ChatMessage? replyTo,
  // }) {
  //   return ChatMessage(
  //     id:             id,
  //     conversationId: conversationId,
  //     senderId:       senderId,
  //     senderName:     senderName,
  //     text:           text,
  //     type:           type,
  //     time:           time,
  //     isMe:           isMe,
  //     status:         status    ?? this.status,
  //     reactions:      reactions ?? this.reactions,
  //     replyTo:        replyTo   ?? this.replyTo,
  //     mediaUrl:       mediaUrl,
  //     fileSize:       fileSize,
  //     fileName:       fileName,
  //     duration:       duration,
  //     isDeleted:      isDeleted ?? this.isDeleted,
  //     isPinned:       isPinned  ?? this.isPinned,
  //     reaction:       reaction  ?? this.reaction,
  //     linkTitle:      linkTitle,
  //     linkUrl:        linkUrl,
  //     localPath:      localPath,
  //     audioDuration:  audioDuration,
  //     audioWave:      audioWave,
  //     replyToId:      replyToId,
  //   );
  // }
  ChatMessage copyWith({
    MessageStatus? status,
    List<MessageReaction>? reactions,
    bool? isDeleted,
    bool? isPinned,
    String? reaction,
    ChatMessage? replyTo,
    MessageType? type, // ✅ add this
  }) {
    final deleted = isDeleted ?? this.isDeleted;
    return ChatMessage(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      senderName: senderName,
      text: text,
      // ✅ if isDeleted flipped to true, force type to deleted
      type: deleted ? MessageType.deleted : (type ?? this.type),
      time: time,
      isMe: isMe,
      status: status ?? this.status,
      reactions: reactions ?? this.reactions,
      replyTo: replyTo ?? this.replyTo,
      mediaUrl: mediaUrl,
      fileSize: fileSize,
      fileName: fileName,
      duration: duration,
      isDeleted: deleted,
      isPinned: isPinned ?? this.isPinned,
      reaction: reaction ?? this.reaction,
      linkTitle: linkTitle,
      linkUrl: linkUrl,
      localPath: localPath,
      audioDuration: audioDuration,
      audioWave: audioWave,
      replyToId: replyToId,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Conversation
// ─────────────────────────────────────────────────────────────────────────────
class Conversation {
  final int id;
  final String displayName;
  final String? displayAvatar;
  final String lastMsg;
  final String type;
  final int unreadCount;
  final int moduleId;
  final bool isMuted;
  final bool isPinned;
  final bool isTyping;
  final bool isDeleted;
  final ChatMessage? lastMessage;
  final DateTime updatedAt;
  final ChatUser? otherUser;

  const Conversation({
    required this.id,
    required this.moduleId,
    required this.displayName,
    this.displayAvatar,
    required this.lastMsg,
    required this.type,
    this.unreadCount = 0,
    this.isMuted = false,
    this.isPinned = false,
    this.isTyping = false,
    this.isDeleted = false,
    this.lastMessage,
    required this.updatedAt,
    this.otherUser,
  });

  bool get isGroup => type == 'group';
  bool get isCourse => type == 'course';

  Conversation copyWith({
    String? displayName,
    String? displayAvatar,
    String? lastMsg,
    String? type,
    int? unreadCount,
    bool? isMuted,
    bool? isPinned,
    bool? isTyping,
    bool? isDeleted,
    ChatMessage? lastMessage,
    DateTime? updatedAt,
    ChatUser? otherUser,
  }) {
    return Conversation(
      id: id,
      moduleId : moduleId,
      displayName: displayName ?? this.displayName,
      displayAvatar: displayAvatar ?? this.displayAvatar,
      lastMsg: lastMsg ?? this.lastMsg,
      type: type ?? this.type,
      unreadCount: unreadCount ?? this.unreadCount,
      isMuted: isMuted ?? this.isMuted,
      isPinned: isPinned ?? this.isPinned,
      isTyping: isTyping ?? this.isTyping,
      isDeleted: isDeleted ?? this.isDeleted,
      lastMessage: lastMessage ?? this.lastMessage,
      updatedAt: updatedAt ?? this.updatedAt,
      otherUser: otherUser ?? this.otherUser,
    );
  }

  factory Conversation.fromJson(Map<String, dynamic> j, int currentUserId) {
    // ── Participants → pick the "other" user for individual chats ────────────
    final participants = j['participants'] as List? ?? [];
    Map<String, dynamic>? otherUserMap;

    if (participants.isNotEmpty) {
      // Each participant entry has a nested 'user' object
      // FIX: was treating the participant row itself as a user map.
      // The actual user data is inside participant['user'].
      final otherParticipant = participants.firstWhere(
        (p) {
          final userId = p is Map ? (p['user_id'] ?? p['id'] ?? 0) : 0;
          return userId != currentUserId;
        },
        orElse: () => participants.first,
      );

      if (otherParticipant is Map) {
        // Prefer the nested user object; fall back to the participant row
        otherUserMap = otherParticipant['user'] is Map
            ? Map<String, dynamic>.from(otherParticipant['user'] as Map)
            : Map<String, dynamic>.from(otherParticipant as Map);
      }
    }

    // ── Last message ─────────────────────────────────────────────────────────
    ChatMessage? lastMsg;
    final lastMsgRaw = j['last_message'];
    if (lastMsgRaw is Map) {
      lastMsg = ChatMessage.fromJson(
        Map<String, dynamic>.from(lastMsgRaw),
        currentUserId,
      );
    }

    // ── is_muted / is_pinned come as int 0/1 from this API ──────────────────
    // FIX: API returns 0/1 integers, not booleans — use == 1 not == true
    final isMuted = j['is_muted'] == true || j['is_muted'] == 1;
    final isPinned = j['is_pinned'] == true || j['is_pinned'] == 1;

    return Conversation(
      id: j['id'] ?? 0,
      moduleId: j['module_id'] ?? 0,
      displayName: j['title'] ?? otherUserMap?['name'] ?? 'Chat',
      displayAvatar: otherUserMap?['avatar'],
      lastMsg: lastMsg?.text ?? '',
      type: j['type'] ?? 'individual',
      unreadCount: j['unread_count'] ?? 0,
      isMuted: isMuted,
      isPinned: isPinned,
      isDeleted: lastMsg?.isDeleted ?? false,
      updatedAt: DateTime.tryParse(j['updated_at'] ?? '') ?? DateTime.now(),
      lastMessage: lastMsg,
      otherUser: otherUserMap != null ? ChatUser.fromJson(otherUserMap) : null,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Chat  (legacy model — kept for screens still using chatsProvider)
// ─────────────────────────────────────────────────────────────────────────────
class Chat {
  final String id;
  final String name;
  final String avatar;
  final String lastMessage;
  final DateTime time;
  final int unread;
  final bool isOnline;
  final bool isMuted;
  final bool isTyping;
  final bool isPinned;
  final bool isGroup;
  final bool isDeleted;

  const Chat({
    required this.id,
    required this.name,
    required this.avatar,
    required this.lastMessage,
    required this.time,
    required this.unread,
    this.isOnline = false,
    this.isMuted = false,
    this.isTyping = false,
    this.isPinned = false,
    this.isGroup = false,
    this.isDeleted = false,
  });
}
