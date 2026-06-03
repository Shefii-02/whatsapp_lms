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
      case 'image':   return MessageType.image;
      case 'video':   return MessageType.video;
      case 'audio':   return MessageType.audio;
      case 'voice':   return MessageType.voice;
      case 'file':    return MessageType.file;
      case 'link':    return MessageType.link;
      case 'deleted': return MessageType.deleted;
      default:        return MessageType.text;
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
    userId:   j['user_id']   ?? 0,
    userName: j['user_name'] ?? '',
    emoji:    j['reaction']  ?? '',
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
  bool online;
  DateTime? lastSeen;

  ChatUser({
    required this.id,
    required this.name,
    this.avatar,
    this.email,
    this.online = false,
    this.lastSeen,
  });

  factory ChatUser.fromJson(Map<String, dynamic> j) => ChatUser(
    id:       j['id']       ?? 0,
    name:     j['name']     ?? '',
    avatar:   j['avatar'],
    email:    j['email'],
    online:   j['online']   == true,
    lastSeen: j['last_seen'] != null
        ? DateTime.tryParse(j['last_seen'])
        : null,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  ChatMessage  (used by both the chat module AND database_service)
// ─────────────────────────────────────────────────────────────────────────────
class ChatMessage {
  final int id;
  final int conversationId;
  final int senderId;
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

  // Extra fields used by the legacy database_service / api_service layer
  final String? reaction;      // single emoji string (legacy)
  final bool isDeleted;
  final bool isPinned;
  final String? linkTitle;
  final String? linkUrl;
  final String? localPath;
  final int? audioDuration;
  final List<double>? audioWave;
  // replyTo as String id (legacy db layer)
  final String? replyToId;

  const ChatMessage({
    required this.id,
    this.conversationId = 0,
    this.senderId       = 0,
    required this.text,
    required this.type,
    required this.time,
    required this.isMe,
    required this.status,
    this.reactions   = const [],
    this.replyTo,
    this.mediaUrl,
    this.fileSize,
    this.fileName,
    this.duration,
    this.reaction,
    this.isDeleted   = false,
    this.isPinned    = false,
    this.linkTitle,
    this.linkUrl,
    this.localPath,
    this.audioDuration,
    this.audioWave,
    this.replyToId,
  });

  // ── From Laravel /chat API ─────────────────────────────────────────────────
  factory ChatMessage.fromJson(Map<String, dynamic> json, int currentUserId) {
    final metaRaw = json['media_meta'];
    Map<String, dynamic>? parsedMeta;
    if (metaRaw != null) {
      parsedMeta = metaRaw is String
          ? jsonDecode(metaRaw) as Map<String, dynamic>
          : Map<String, dynamic>.from(metaRaw as Map);
    }

    return ChatMessage(
      id:             json['id']              ?? 0,
      conversationId: json['conversation_id'] ?? 0,
      senderId:       json['sender_id']       ?? 0,
      // FIX: Laravel sends 'message' field, not 'text'
      text:           json['message']         ?? json['text'] ?? '',
      type:           MessageTypeX.fromString(json['type'] ?? 'text'),
      mediaUrl:       json['media_url'],
      fileSize:       parsedMeta?['size'],
      fileName:       parsedMeta?['file_name'],
      duration:       parsedMeta?['duration'],
      isMe:           (json['sender_id'] ?? 0) == currentUserId,
      time:           DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      status:         MessageStatus.sent,
      isDeleted:      json['is_deleted'] == true,
      isPinned:       json['is_pinned']  == true,
    );
  }

  // ── From local API service (non-chat-module routes) ───────────────────────
  factory ChatMessage.fromApiJson(Map<String, dynamic> json) {
    final typeStr   = json['type']   as String? ?? 'text';
    final statusStr = json['status'] as String? ?? 'sent';

    return ChatMessage(
      id:     int.tryParse(json['id'].toString()) ?? 0,
      text:   json['text'] ?? json['message'] ?? '',
      type:   MessageTypeX.fromString(typeStr),
      status: MessageStatus.values.firstWhere(
        (e) => e.name == statusStr,
        orElse: () => MessageStatus.sent,
      ),
      time:       DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      isMe:       json['is_me'] == true,
      isDeleted:  json['is_deleted'] == true,
      isPinned:   json['is_pinned']  == true,
      fileName:   json['file_name'],
      fileSize:   json['file_size'] != null
          ? (json['file_size'] as num).toInt()
          : null,
      linkTitle:  json['link_title'],
      linkUrl:    json['link_url'],
      replyToId:  json['reply_to']?.toString(),
      audioDuration: json['audio_duration'],
      localPath:  json['file_path'],
      reaction:   json['reaction'],
    );
  }

  // ── Optimistic placeholder while sending ──────────────────────────────────
  factory ChatMessage.localPlaceholder({
    required int conversationId,
    required String text,
    required MessageType type,
    ChatMessage? replyTo,
  }) {
    return ChatMessage(
      id:             DateTime.now().millisecondsSinceEpoch,
      conversationId: conversationId,
      senderId:       0,
      text:           text,
      type:           type,
      time:           DateTime.now(),
      isMe:           true,
      status:         MessageStatus.sending,
      replyTo:        replyTo,
    );
  }

  ChatMessage copyWith({
    MessageStatus?        status,
    List<MessageReaction>? reactions,
    bool?                 isDeleted,
    bool?                 isPinned,
    String?               reaction,
  }) {
    return ChatMessage(
      id:             id,
      conversationId: conversationId,
      senderId:       senderId,
      text:           text,
      type:           type,
      time:           time,
      isMe:           isMe,
      status:         status    ?? this.status,
      reactions:      reactions ?? this.reactions,
      replyTo:        replyTo,
      mediaUrl:       mediaUrl,
      fileSize:       fileSize,
      fileName:       fileName,
      duration:       duration,
      isDeleted:      isDeleted ?? this.isDeleted,
      isPinned:       isPinned  ?? this.isPinned,
      reaction:       reaction  ?? this.reaction,
      linkTitle:      linkTitle,
      linkUrl:        linkUrl,
      localPath:      localPath,
      audioDuration:  audioDuration,
      audioWave:      audioWave,
      replyToId:      replyToId,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Conversation  (used by the chat module)
// ─────────────────────────────────────────────────────────────────────────────
class Conversation {
  final int id;
  final String displayName;
  final String? displayAvatar;
  // FIX: no longer a final — derived from lastMessage for display
  String lastMsg;
  final String type;
  int unreadCount;
  bool isMuted;
  bool isPinned;
  bool isTyping;
  ChatMessage? lastMessage;
  DateTime updatedAt;
  ChatUser? otherUser;

  Conversation({
    required this.id,
    required this.displayName,
    this.displayAvatar,
    required this.lastMsg,
    required this.type,
    this.unreadCount = 0,
    this.isMuted     = false,
    this.isPinned    = false,
    this.isTyping    = false,
    this.lastMessage,
    required this.updatedAt,
    this.otherUser,
  });

  factory Conversation.fromJson(Map<String, dynamic> j, int currentUserId) {
    final participants = j['participants'] as List? ?? [];
    Map<String, dynamic>? fallbackUser;
    if (participants.isNotEmpty) {
      fallbackUser = participants.firstWhere(
        (p) => (p['id'] ?? 0) != currentUserId,
        orElse: () => participants.first,
      );
    }

    ChatMessage? lastMsg;
    if (j['last_message'] != null) {
      lastMsg = ChatMessage.fromJson(
        j['last_message'] as Map<String, dynamic>,
        currentUserId,
      );
    }

    return Conversation(
      id:            j['id']         ?? 0,
      displayName:   j['title']      ?? fallbackUser?['name'] ?? 'Group Chat',
      displayAvatar: fallbackUser?['avatar'],
      // FIX: use 'message' field (matching ChatMessage.fromJson)
      lastMsg:       lastMsg?.text   ?? '',
      type:          j['type']       ?? 'individual',
      unreadCount:   j['unread_count'] ?? 0,
      isMuted:       j['is_muted']   == true,
      isPinned:      j['is_pinned']  == true,
      updatedAt:     DateTime.tryParse(j['updated_at'] ?? '') ?? DateTime.now(),
      lastMessage:   lastMsg,
      otherUser:     fallbackUser != null
          ? ChatUser.fromJson(fallbackUser)
          : null,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Chat  (legacy model used by database_service / api_service)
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
    this.isOnline  = false,
    this.isMuted   = false,
    this.isTyping  = false,
    this.isPinned  = false,
    this.isGroup   = false,
    this.isDeleted = false,
  });
}
