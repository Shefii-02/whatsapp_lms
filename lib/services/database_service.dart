import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('chat_cache.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // ── Create Chats Table ──────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE chats (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        avatar TEXT NOT NULL,
        lastMessage TEXT NOT NULL,
        time INTEGER NOT NULL,
        unread INTEGER DEFAULT 0,
        isOnline INTEGER DEFAULT 0,
        isMuted INTEGER DEFAULT 0,
        isTyping INTEGER DEFAULT 0,
        isPinned INTEGER DEFAULT 0,
        isGroup INTEGER DEFAULT 0,
        isDeleted INTEGER DEFAULT 0
      )
    ''');

    // ── Create Messages Table ────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE messages (
        id TEXT PRIMARY KEY,
        chatId TEXT NOT NULL,
        text TEXT NOT NULL,
        reaction TEXT,
        isDeleted INTEGER DEFAULT 0,
        isMe INTEGER DEFAULT 0,
        time INTEGER NOT NULL,
        type TEXT NOT NULL,
        status TEXT NOT NULL,
        isPinned INTEGER DEFAULT 0,
        fileName TEXT,
        fileSize REAL,
        linkTitle TEXT,
        linkUrl TEXT,
        replyTo TEXT,
        audioDuration INTEGER,
        audioWave TEXT,
        localPath TEXT,
        isPending INTEGER DEFAULT 0,
        FOREIGN KEY (chatId) REFERENCES chats (id) ON DELETE CASCADE
      )
    ''');
  }

  // ── Chat CRUD operations ──────────────────────────────────────────────────

  Future<void> saveChats(List<Chat> chats) async {
    final db = await instance.database;
    final batch = db.batch();
    for (final chat in chats) {
      batch.insert(
        'chats',
        {
          'id': chat.id,
          'name': chat.name,
          'avatar': chat.avatar,
          'lastMessage': chat.lastMessage,
          'time': chat.time.millisecondsSinceEpoch,
          'unread': chat.unread,
          'isOnline': chat.isOnline ? 1 : 0,
          'isMuted': chat.isMuted ? 1 : 0,
          'isTyping': chat.isTyping ? 1 : 0,
          'isPinned': chat.isPinned ? 1 : 0,
          'isGroup': chat.isGroup ? 1 : 0,
          'isDeleted': chat.isDeleted ? 1 : 0,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Chat>> getChats() async {
    final db = await instance.database;
    final maps = await db.query('chats', orderBy: 'isPinned DESC, time DESC');

    return maps.map((m) {
      return Chat(
        id: m['id'] as String,
        name: m['name'] as String,
        avatar: m['avatar'] as String,
        lastMessage: m['lastMessage'] as String,
        time: DateTime.fromMillisecondsSinceEpoch(m['time'] as int),
        unread: m['unread'] as int,
        isOnline: (m['isOnline'] as int) == 1,
        isMuted: (m['isMuted'] as int) == 1,
        isTyping: (m['isTyping'] as int) == 1,
        isPinned: (m['isPinned'] as int) == 1,
        isGroup: (m['isGroup'] as int) == 1,
        isDeleted: (m['isDeleted'] as int) == 1,
      );
    }).toList();
  }

  // ── Message CRUD operations ───────────────────────────────────────────────

  Future<void> saveMessage(ChatMessage msg, String chatId, {bool isPending = false}) async {
    final db = await instance.database;
    final audioWaveStr = msg.audioWave?.join(',');
    
    await db.insert(
      'messages',
      {
        'id': msg.id,
        'chatId': chatId,
        'text': msg.text,
        'reaction': msg.reaction,
        'isDeleted': msg.isDeleted ? 1 : 0,
        'isMe': msg.isMe ? 1 : 0,
        'time': msg.time.millisecondsSinceEpoch,
        'type': msg.type.name,
        'status': msg.status.name,
        'isPinned': msg.isPinned ? 1 : 0,
        'fileName': msg.fileName,
        'fileSize': msg.fileSize,
        'linkTitle': msg.linkTitle,
        'linkUrl': msg.linkUrl,
        'replyTo': msg.replyTo,
        'audioDuration': msg.audioDuration,
        'audioWave': audioWaveStr,
        'localPath': msg.localPath,
        'isPending': isPending ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Update last message in parent chat
    await db.update(
      'chats',
      {
        'lastMessage': msg.type == MessageType.text ? msg.text : '[${msg.type.name}]',
        'time': msg.time.millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [chatId],
    );
  }

  Future<void> deleteMessage(String msgId) async {
    final db = await instance.database;
    await db.update(
      'messages',
      {
        'isDeleted': 1,
        'type': MessageType.deleted.name,
        'text': '',
      },
      where: 'id = ?',
      whereArgs: [msgId],
    );
  }

  Future<void> updateMessageStatus(String msgId, MessageStatus status) async {
    final db = await instance.database;
    await db.update(
      'messages',
      {
        'status': status.name,
      },
      where: 'id = ?',
      whereArgs: [msgId],
    );
  }

  Future<void> updateMessageId(String oldId, String newId, MessageStatus status) async {
    final db = await instance.database;
    await db.update(
      'messages',
      {
        'id': newId,
        'status': status.name,
        'isPending': 0,
      },
      where: 'id = ?',
      whereArgs: [oldId],
    );
  }

  Future<List<ChatMessage>> getMessagesForChat(String chatId) async {
    final db = await instance.database;
    final maps = await db.query(
      'messages',
      where: 'chatId = ?',
      whereArgs: [chatId],
      orderBy: 'time ASC',
    );

    return maps.map((m) {
      final typeStr = m['type'] as String;
      final statusStr = m['status'] as String;
      
      final type = MessageType.values.firstWhere(
        (e) => e.name == typeStr,
        orElse: () => MessageType.text,
      );
      
      final status = MessageStatus.values.firstWhere(
        (e) => e.name == statusStr,
        orElse: () => MessageStatus.sent,
      );

      final audioWaveStr = m['audioWave'] as String?;
      List<double>? audioWave;
      if (audioWaveStr != null && audioWaveStr.isNotEmpty) {
        try {
          audioWave = audioWaveStr.split(',').map(double.parse).toList();
        } catch (_) {}
      }

      // SQLite store isPending as 1/0, we read it
      final isPending = (m['isPending'] as int) == 1;

      return ChatMessage(
        id: m['id'] as String,
        text: m['text'] as String,
        reaction: m['reaction'] as String?,
        isDeleted: (m['isDeleted'] as int) == 1,
        isMe: (m['isMe'] as int) == 1,
        time: DateTime.fromMillisecondsSinceEpoch(m['time'] as int),
        type: type,
        // If message is pending API sync, force showing sent/sending visual state
        status: isPending ? MessageStatus.sent : status,
        isPinned: (m['isPinned'] as int) == 1,
        fileName: m['fileName'] as String?,
        fileSize: m['fileSize'] as double?,
        linkTitle: m['linkTitle'] as String?,
        linkUrl: m['linkUrl'] as String?,
        replyTo: m['replyTo'] as String?,
        audioDuration: m['audioDuration'] as int?,
        audioWave: audioWave,
        localPath: m['localPath'] as String?,
      );
    }).toList();
  }

  // ── Pending/Unsent Sync Queue Operations ───────────────────────────────────

  Future<List<Map<String, dynamic>>> getPendingMessages() async {
    final db = await instance.database;
    return await db.query(
      'messages',
      where: 'isPending = ?',
      whereArgs: [1],
      orderBy: 'time ASC',
    );
  }

  Future<void> clearPendingFlag(String msgId) async {
    final db = await instance.database;
    await db.update(
      'messages',
      {'isPending': 0},
      where: 'id = ?',
      whereArgs: [msgId],
    );
  }
}
