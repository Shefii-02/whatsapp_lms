class Announcement {
  final int id;
  final String title;
  final String content;
  final String? image;

  final int priority;
  final int position;

  final bool isPinned;
  final bool isRead;
  final bool isClicked;

  final String? startDate;
  final String? endDate;
  final String? readAt;

  final DateTime createdAt;

  const Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.image,
    this.priority = 0,
    this.position = 0,
    this.isPinned = false,
    this.isRead = false,
    this.isClicked = false,
    this.startDate,
    this.endDate,
    this.readAt,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: _toInt(json['id']),
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      image: json['image']?.toString(),

      priority: _toInt(json['priority']),
      position: _toInt(json['position']),

      isPinned: _toBool(json['is_pinned']),
      isRead: _toBool(json['is_read']),
      isClicked: _toBool(json['is_clicked']),

      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString(),
      readAt: json['read_at']?.toString(),

      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'image': image,
      'priority': priority,
      'position': position,
      'is_pinned': isPinned,
      'is_read': isRead,
      'is_clicked': isClicked,
      'start_date': startDate,
      'end_date': endDate,
      'read_at': readAt,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Announcement copyWith({
    int? id,
    String? title,
    String? content,
    String? image,
    int? priority,
    int? position,
    bool? isPinned,
    bool? isRead,
    bool? isClicked,
    String? startDate,
    String? endDate,
    String? readAt,
    DateTime? createdAt,
  }) {
    return Announcement(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      image: image ?? this.image,
      priority: priority ?? this.priority,
      position: position ?? this.position,
      isPinned: isPinned ?? this.isPinned,
      isRead: isRead ?? this.isRead,
      isClicked: isClicked ?? this.isClicked,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static bool _toBool(dynamic value) {
    if (value == null) return false;

    if (value is bool) return value;

    if (value is int) return value == 1;

    if (value is String) {
      return value == '1' ||
          value.toLowerCase() == 'true';
    }

    return false;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;

    if (value is int) return value;

    return int.tryParse(value.toString()) ?? 0;
  }

  @override
  String toString() {
    return 'Announcement('
        'id: $id, '
        'title: $title, '
        'isRead: $isRead, '
        'isClicked: $isClicked'
        ')';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Announcement &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;
}