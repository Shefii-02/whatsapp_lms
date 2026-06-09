// lib/features/courses/models/course_models.dart

// ─── Enums ────────────────────────────────────────────────────────────────────

enum ClassStatus { upcoming, live, completed }

enum MaterialType { pdf, voice, docx, image, other }

MaterialType materialTypeFromString(String? s) => switch (s?.toLowerCase()) {
      'pdf'                                    => MaterialType.pdf,
      'mp3' || 'wav' || 'aac' || 'voice'       => MaterialType.voice,
      'docx' || 'doc'                          => MaterialType.docx,
      'jpg' || 'jpeg' || 'png' || 'gif' || 'webp' || 'image' => MaterialType.image,
      _ => MaterialType.other,
    };

// ─── Course (list item) ───────────────────────────────────────────────────────

class Course {
  final int id;
  final String name;
  final String? description;
  final String? teacherName;
  final String? teacherAvatar;
  final String? category;
  final int? totalClasses;
  final int? completedClasses;
  final DateTime? expiresAt;
  final String status; // active | expired | pending

  const Course({
    required this.id,
    required this.name,
    this.description,
    this.teacherName,
    this.teacherAvatar,
    this.category,
    this.totalClasses,
    this.completedClasses,
    this.expiresAt,
    required this.status,
  });

  double get progress {
    if (totalClasses == null || totalClasses == 0) return 0;
    return (completedClasses ?? 0) / totalClasses!;
  }

  bool get isExpired =>
      expiresAt != null && expiresAt!.isBefore(DateTime.now());

  factory Course.fromJson(Map<String, dynamic> j) => Course(
        id:               j['id'],
        name:             j['name'] ?? '',
        description:      j['description'],
        teacherName:      j['teacher_name'],
        teacherAvatar:    j['teacher_avatar'],
        category:         j['category'],
        totalClasses:     j['total_classes'],
        completedClasses: j['completed_classes'],
        expiresAt: j['expires_at'] != null
            ? DateTime.parse(j['expires_at'])
            : null,
        status: j['status'] ?? 'active',
      );
}

// ─── CourseClass ──────────────────────────────────────────────────────────────

class CourseClass {
  final int id;
  final String title;
  final String? description;
  final DateTime? scheduledAt;
  final int? durationMinutes;
  final ClassStatus status;
  final String? meetingUrl;  // for live classes
  final String? recordingUrl; // for completed classes
  final String? teacherName;
  final String? teacherAvatar;
  final int? attendanceCount;

  const CourseClass({
    required this.id,
    required this.title,
    this.description,
    this.scheduledAt,
    this.durationMinutes,
    required this.status,
    this.meetingUrl,
    this.recordingUrl,
    this.teacherName,
    this.teacherAvatar,
    this.attendanceCount,
  });

  factory CourseClass.fromJson(Map<String, dynamic> j) {
    final statusStr = j['status'] as String? ?? 'upcoming';
    final status = switch (statusStr) {
      'live'      => ClassStatus.live,
      'completed' => ClassStatus.completed,
      _           => ClassStatus.upcoming,
    };

    return CourseClass(
      id:               j['id'],
      title:            j['title'] ?? 'Class',
      description:      j['description'],
      scheduledAt: j['scheduled_at'] != null
          ? DateTime.parse(j['scheduled_at'])
          : null,
      durationMinutes:  j['duration_minutes'],
      status:           status,
      meetingUrl:       j['meeting_url'],
      recordingUrl:     j['recording_url'],
      teacherName:      j['teacher_name'],
      teacherAvatar:    j['teacher_avatar'],
      attendanceCount:  j['attendance_count'],
    );
  }
}

// ─── CourseMaterial ───────────────────────────────────────────────────────────

class CourseMaterial {
  final int id;
  final String title;
  final String? description;
  final MaterialType type;
  final String fileUrl;
  final String? fileExtension;
  final double? fileSizeMb;
  final DateTime? uploadedAt;
  final String? uploadedBy;

  const CourseMaterial({
    required this.id,
    required this.title,
    this.description,
    required this.type,
    required this.fileUrl,
    this.fileExtension,
    this.fileSizeMb,
    this.uploadedAt,
    this.uploadedBy,
  });

  factory CourseMaterial.fromJson(Map<String, dynamic> j) {
    final ext  = j['file_extension'] as String?;
    final type = materialTypeFromString(ext ?? j['type']);

    return CourseMaterial(
      id:             j['id'],
      title:          j['title'] ?? 'Material',
      description:    j['description'],
      type:           type,
      fileUrl:        j['file_url'] ?? '',
      fileExtension:  ext,
      fileSizeMb:     (j['file_size_mb'] as num?)?.toDouble(),
      uploadedAt: j['uploaded_at'] != null
          ? DateTime.parse(j['uploaded_at'])
          : null,
      uploadedBy: j['uploaded_by'],
    );
  }
}

// ─── CourseDetail (full) ──────────────────────────────────────────────────────

class CourseDetail {
  final Course course;
  final List<CourseClass> classes;
  final List<CourseMaterial> materials;

  const CourseDetail({
    required this.course,
    required this.classes,
    required this.materials,
  });

  List<CourseClass> get upcomingAndLive => classes
      .where((c) => c.status == ClassStatus.upcoming || c.status == ClassStatus.live)
      .toList()
    ..sort((a, b) => (a.scheduledAt ?? DateTime(2100))
        .compareTo(b.scheduledAt ?? DateTime(2100)));

  List<CourseClass> get completed => classes
      .where((c) => c.status == ClassStatus.completed)
      .toList()
    ..sort((a, b) => (b.scheduledAt ?? DateTime(0))
        .compareTo(a.scheduledAt ?? DateTime(0)));

  factory CourseDetail.fromJson(Map<String, dynamic> j) {
    final courseJson    = j['course']    as Map<String, dynamic>;
    final classesJson   = j['classes']   as List? ?? [];
    final materialsJson = j['materials'] as List? ?? [];

    return CourseDetail(
      course:    Course.fromJson(courseJson),
      classes:   classesJson.map((e) => CourseClass.fromJson(e)).toList(),
      materials: materialsJson.map((e) => CourseMaterial.fromJson(e)).toList(),
    );
  }
}
