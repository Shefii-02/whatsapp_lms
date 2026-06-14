class ClassAlert {
  final String id;
  final int courseId;
  final String subject;
  final String teacher;
  final String className;
  final String time;
  final String message;
  final bool alarmEnabled;
  final DateTime sentAt;

  const ClassAlert({
    required this.id,
    required this.courseId,
    required this.subject,
    required this.teacher,
    required this.className,
    required this.time,
    required this.message,
    required this.alarmEnabled,
    required this.sentAt,
  });
}