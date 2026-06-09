enum MessageType { text, image, file, link, audio, video, deleted }

enum MessageStatus { sent, delivered, read }

class ChatMessage {
  final String id;
  final String text;
  String? reaction;
  bool isDeleted;
  final bool isMe;
  final DateTime time;
  final MessageType type;
  final MessageStatus status;
  bool isPinned;
  final String? fileName;
  final double? fileSize;
  final String? linkTitle;
  final String? linkUrl;
  final String? replyTo;
  final int? audioDuration;
  final List<double>? audioWave;
  final String? localPath; // path from image_picker / file_picker

  ChatMessage({
    required this.id,
    required this.text,
    this.reaction,
    this.isDeleted = false,
    required this.isMe,
    required this.time,
    this.type = MessageType.text,
    this.status = MessageStatus.read,
    this.isPinned = false,
    this.fileName,
    this.fileSize,
    this.linkTitle,
    this.linkUrl,
    this.replyTo,
    this.audioDuration,
    this.audioWave,
    this.localPath,
  });

  ChatMessage copyWith({
    String? id,
    String? text,
    String? reaction,
    bool? isDeleted,
    bool? isMe,
    DateTime? time,
    MessageType? type,
    MessageStatus? status,
    bool? isPinned,
    String? fileName,
    double? fileSize,
    String? linkTitle,
    String? linkUrl,
    String? replyTo,
    int? audioDuration,
    List<double>? audioWave,
    String? localPath,
  }) => ChatMessage(
    id: id ?? this.id,
    text: text ?? this.text,
    reaction: reaction ?? this.reaction,
    isDeleted: isDeleted ?? this.isDeleted,
    isMe: isMe ?? this.isMe,
    time: time ?? this.time,
    type: type ?? this.type,
    status: status ?? this.status,
    isPinned: isPinned ?? this.isPinned,
    fileName: fileName ?? this.fileName,
    fileSize: fileSize ?? this.fileSize,
    linkTitle: linkTitle ?? this.linkTitle,
    linkUrl: linkUrl ?? this.linkUrl,
    replyTo: replyTo ?? this.replyTo,
    audioDuration: audioDuration ?? this.audioDuration,
    audioWave: audioWave ?? this.audioWave,
    localPath: localPath ?? this.localPath,
  );
}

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
    this.unread = 0,
    this.isOnline = false,
    this.isMuted = false,
    this.isTyping = false,
    this.isPinned = false,
    this.isGroup = false,
    this.isDeleted = false,
  });
}


class PaymentRecord {
  final String id;
  final String contact;
  final String avatar;
  final String note;
  final double amount;
  final DateTime date;
  final bool isIncoming;
  final bool isPending;
  final bool isOverdue;

  const PaymentRecord({
    required this.id,
    required this.contact,
    required this.avatar,
    required this.note,
    required this.amount,
    required this.date,
    this.isIncoming = false,
    this.isPending = false,
    this.isOverdue = false,
  });
}

class StatusUpdate {
  final String name;
  final String avatar;
  final DateTime time;
  final int count;
  final bool isMine;
  final double progress;

  const StatusUpdate({
    required this.name,
    required this.avatar,
    required this.time,
    this.count = 1,
    this.isMine = false,
    this.progress = 1.0,
  });
}

class SampleData {
  static final List<Chat> chats = [
    Chat(
      id: '1',
      name: 'Jenny ❤️',
      avatar: '🙎‍♀️',
      lastMessage: 'You reacted 😊 to "That\'s good advice, Marty."',
      time: DateTime.now().subtract(const Duration(minutes: 6)),
      unread: 0,
      isOnline: true,
      isPinned: true,
    ),
    Chat(
      id: '2',
      name: 'Mom 💕',
      avatar: '🧑‍🦱',
      lastMessage: 'Mom is typing…',
      time: DateTime.now().subtract(const Duration(minutes: 15)),
      unread: 2,
      isMuted: true,
      isTyping: true,
    ),
    Chat(
      id: '3',
      name: 'Daddy',
      avatar: '👨',
      lastMessage: 'I mean he wrecked it! 😅',
      time: DateTime.now().subtract(const Duration(minutes: 18)),
      unread: 0,
    ),
    Chat(
      id: '4',
      name: 'Biff Tannen',
      avatar: '🧔',
      lastMessage: 'Say hi to your mom for me.',
      time: DateTime.now().subtract(const Duration(minutes: 37)),
      unread: 0,
    ),
    Chat(
      id: '5',
      name: 'Clocktower Lady',
      avatar: '🧓‍♀️',
      lastMessage: '📸 Save the clock tower?',
      time: DateTime.now().subtract(const Duration(hours: 4)),
      unread: 0,
    ),
    Chat(
      id: '6',
      name: 'Mr. Strickland',
      avatar: '👨‍🏫',
      lastMessage: 'You deleted this message.',
      time: DateTime.now().subtract(const Duration(hours: 15)),
      unread: 0,
      isDeleted: true,
    ),
    Chat(
      id: '7',
      name: 'Doc Brown ⚡',
      avatar: '👨‍🔬',
      lastMessage: 'Great Scott! 1.21 gigawatts!',
      time: DateTime.now().subtract(const Duration(days: 1)),
      unread: 7,
    ),
    Chat(
      id: '8',
      name: 'Enchantment Under Sea 🎵',
      avatar: '🎸',
      lastMessage: 'George: Is anyone in there?',
      time: DateTime.now().subtract(const Duration(days: 1)),
      unread: 0,
      isGroup: true,
    ),
  ];

  static List<ChatMessage> get messages => [
    ChatMessage(
      id: 'm1',
      text: 'Hey Marty! Are you coming to the dance? 💃',
      isMe: false,
      time: _t(17, 55),
    ),
    ChatMessage(
      id: 'm2',
      text: 'Yeah! I\'ll be there. Should be fun 🎸',
      isMe: true,
      time: _t(17, 56),
      status: MessageStatus.read,
    ),
    ChatMessage(
      id: 'm3',
      text: 'Check this out! 👀',
      isMe: false,
      time: _t(18, 2),
      type: MessageType.link,
      linkTitle: 'Hill Valley Science Fair 1955',
      linkUrl: 'hillvalley.edu/science-fair',
    ),
    ChatMessage(
      id: 'm4',
      text: 'flux_capacitor_manual.pdf',
      isMe: true,
      time: _t(18, 10),
      type: MessageType.file,
      fileName: 'flux_capacitor_manual.pdf',
      fileSize: 2.1,
      status: MessageStatus.read,
    ),
    ChatMessage(
      id: 'm5',
      text: 'Hill Valley, 1955 📸',
      isMe: false,
      time: _t(18, 11),
      type: MessageType.image,
    ),
    ChatMessage(
      id: 'm6',
      text: '📍 Meet me at the mall – Hill Valley Mall, Sat 8pm',
      isMe: true,
      time: _t(18, 13),
      isPinned: true,
      status: MessageStatus.read,
    ),
    ChatMessage(
      id: 'm7',
      text: '',
      isMe: false,
      time: _t(18, 14),
      type: MessageType.audio,
      audioDuration: 12,
      audioWave: [
        0.2,
        0.5,
        0.8,
        0.4,
        0.9,
        0.3,
        0.6,
        0.7,
        0.2,
        0.5,
        0.8,
        0.6,
        0.3,
        0.9,
        0.4,
        0.7,
        0.5,
        0.2,
        0.8,
        0.6,
        0.3,
        0.7,
        0.4,
        0.9,
        0.5,
        0.2,
        0.6,
        0.8,
        0.3,
        0.7,
        0.4,
        0.9,
        0.2,
        0.5,
        0.8,
        0.6,
        0.3,
        0.7,
        0.4,
        0.5,
      ],
    ),
    ChatMessage(
      id: 'm8',
      text: '',
      isMe: true,
      time: _t(18, 15),
      type: MessageType.video,
      audioDuration: 28,
      status: MessageStatus.read,
    ),
    ChatMessage(
      id: 'm9',
      text: 'That\'s good advice, Marty. 😊',
      isMe: false,
      time: _t(18, 16),
    ),
  ];

  static DateTime _t(int h, int m) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, h, m);
  }

  static final List<StatusUpdate> statuses = [
    StatusUpdate(
      name: 'My Status',
      avatar: '🦸‍♂️',
      time: DateTime.now(),
      isMine: true,
      count: 0,
      progress: 0,
    ),
    StatusUpdate(
      name: 'Jenny ❤️',
      avatar: '🙎‍♀️',
      time: DateTime.now().subtract(const Duration(minutes: 2)),
      count: 3,
      progress: 1.0,
    ),
    StatusUpdate(
      name: 'Doc Brown ⚡',
      avatar: '👨‍🔬',
      time: DateTime.now().subtract(const Duration(hours: 1)),
      count: 2,
      progress: 0.6,
    ),
    StatusUpdate(
      name: 'Daddy',
      avatar: '👨',
      time: DateTime.now().subtract(const Duration(hours: 5)),
      count: 1,
      progress: 0.4,
    ),
  ];

  static final List<PaymentRecord> paidRecords = [
    PaymentRecord(
      id: 'p1',
      contact: 'Jenny',
      avatar: '🙎‍♀️',
      note: 'Coffee ☕',
      amount: 150,
      date: DateTime(2025, 5, 20),
      isIncoming: false,
    ),
    PaymentRecord(
      id: 'p2',
      contact: 'Doc Brown',
      avatar: '👨‍🔬',
      note: 'Parts 🔧',
      amount: 850,
      date: DateTime(2025, 5, 18),
      isIncoming: true,
    ),
    PaymentRecord(
      id: 'p3',
      contact: 'Daddy',
      avatar: '👨',
      note: 'Movie tickets 🎬',
      amount: 320,
      date: DateTime(2025, 5, 15),
      isIncoming: false,
    ),
    PaymentRecord(
      id: 'p4',
      contact: 'Biff Tannen',
      avatar: '🧔',
      note: 'Bet 🎲',
      amount: 500,
      date: DateTime(2025, 4, 30),
      isIncoming: true,
    ),
    PaymentRecord(
      id: 'p5',
      contact: 'Jenny',
      avatar: '🙎‍♀️',
      note: 'Dinner 🍔',
      amount: 280,
      date: DateTime(2025, 4, 22),
      isIncoming: false,
    ),
  ];

  static final List<PaymentRecord> pendingRecords = [
    PaymentRecord(
      id: 'q1',
      contact: 'Biff Tannen',
      avatar: '🧔',
      note: 'Rent split 🏠',
      amount: 1200,
      date: DateTime(2025, 5, 25),
      isIncoming: false,
      isPending: true,
    ),
    PaymentRecord(
      id: 'q2',
      contact: 'Clocktower Lady',
      avatar: '🧓‍♀️',
      note: 'Donation ⚡',
      amount: 121,
      date: DateTime(2025, 5, 28),
      isIncoming: false,
      isPending: true,
    ),
    PaymentRecord(
      id: 'q3',
      contact: 'Doc Brown',
      avatar: '👨‍🔬',
      note: 'Fuel ⛽',
      amount: 450,
      date: DateTime(2025, 5, 10),
      isIncoming: true,
      isPending: true,
      isOverdue: true,
    ),
  ];
}
