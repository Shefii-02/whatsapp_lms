// lib/models/class_model.dart

enum ClassStatus { upcoming, live, completed }

class ClassModel {
  final int id;
  final String title;
  final String? description;
  final DateTime startTime;
  final DateTime endTime;
  final String? teacherName;
  final String? teacherAvatar;
  final String? classLink;
  final String? recordLink;
  final String rawStatus; // from API: 'upcoming' | 'live' | 'completed'

  const ClassModel({
    required this.id,
    required this.title,
    this.description,
    required this.startTime,
    required this.endTime,
    this.teacherName,
    this.teacherAvatar,
    this.classLink,
    this.recordLink,
    required this.rawStatus,
  });

  // ── Derived status — trust API status first, then derive from time ────────
  ClassStatus get status {
    if (rawStatus == 'completed') return ClassStatus.completed;
    if (rawStatus == 'live') return ClassStatus.live;
    final now = DateTime.now();
    if (now.isAfter(startTime) && now.isBefore(endTime)) return ClassStatus.live;
    if (now.isAfter(endTime)) return ClassStatus.completed;
    return ClassStatus.upcoming;
  }

  bool get isLive      => status == ClassStatus.live;
  bool get isCompleted => status == ClassStatus.completed;
  bool get isUpcoming  => status == ClassStatus.upcoming;

  factory ClassModel.fromJson(Map<String, dynamic> j) => ClassModel(
    id:            j['id'] ?? 0,
    title:         j['title'] ?? '',
    description:   j['description'],
    startTime:     DateTime.tryParse(j['start_time'] ?? '') ?? DateTime.now(),
    endTime:       DateTime.tryParse(j['end_time']   ?? '') ?? DateTime.now(),
    teacherName:   j['teacher']?['name'],
    teacherAvatar: j['teacher']?['avatar'],
    classLink:     j['class_link'],
    recordLink:    j['record_link'],
    rawStatus:     j['status'] ?? 'upcoming',
  );
}