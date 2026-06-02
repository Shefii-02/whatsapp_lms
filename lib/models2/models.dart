// ─────────────────────────────────────────────────────────────────────────────
//  Models
// ─────────────────────────────────────────────────────────────────────────────

enum AlertTarget { absentOnly, allStudents, specific }
enum StudentStatus { absent, present }

class ClassInfo {
  final String subject;
  final String teacher;
  final String className;
  final String time;
  final int joined;
  final int absent;
  final int total;

  const ClassInfo({
    required this.subject,
    required this.teacher,
    required this.className,
    required this.time,
    required this.joined,
    required this.absent,
    required this.total,
  });
}

class Student {
  final String id;
  final String name;
  final String rollNo;
  final StudentStatus status;
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, 2).toUpperCase();
  }

  const Student({
    required this.id,
    required this.name,
    required this.rollNo,
    required this.status,
  });
}

class ClassAlert {
  final String id;
  final String subject;
  final String teacher;
  final String className;
  final String time;
  final String message;
  final bool alarmEnabled;
  final DateTime sentAt;

  const ClassAlert({
    required this.id,
    required this.subject,
    required this.teacher,
    required this.className,
    required this.time,
    required this.message,
    required this.alarmEnabled,
    required this.sentAt,
  });
}

// ── Sample Data ───────────────────────────────────────────────────────────────
class SampleData {
  static const classInfo = ClassInfo(
    subject: 'Mathematics',
    teacher: 'Mr. Rahul',
    className: 'Class 10B',
    time: '10:00 AM',
    joined: 18,
    absent: 14,
    total: 32,
  );

  static final List<Student> students = [
    // Absent first
    const Student(id:'s1',  name:'Ravi Anand',    rollNo:'Roll 12', status: StudentStatus.absent),
    const Student(id:'s2',  name:'Sneha Menon',   rollNo:'Roll 28', status: StudentStatus.absent),
    const Student(id:'s3',  name:'Arjun Kumar',   rollNo:'Roll 42', status: StudentStatus.absent),
    const Student(id:'s4',  name:'Meera Nair',    rollNo:'Roll 7',  status: StudentStatus.absent),
    const Student(id:'s5',  name:'Kiran Raj',     rollNo:'Roll 15', status: StudentStatus.absent),
    const Student(id:'s6',  name:'Divya Pillai',  rollNo:'Roll 3',  status: StudentStatus.absent),
    const Student(id:'s7',  name:'Ajay Mohan',    rollNo:'Roll 19', status: StudentStatus.absent),
    const Student(id:'s8',  name:'Lakshmi Das',   rollNo:'Roll 31', status: StudentStatus.absent),
    const Student(id:'s9',  name:'Suresh Kumar',  rollNo:'Roll 9',  status: StudentStatus.absent),
    const Student(id:'s10', name:'Pooja Singh',   rollNo:'Roll 22', status: StudentStatus.absent),
    const Student(id:'s11', name:'Rahul Verma',   rollNo:'Roll 37', status: StudentStatus.absent),
    const Student(id:'s12', name:'Anita Sharma',  rollNo:'Roll 11', status: StudentStatus.absent),
    const Student(id:'s13', name:'Vijay Nambiar', rollNo:'Roll 26', status: StudentStatus.absent),
    const Student(id:'s14', name:'Geetha Rajan',  rollNo:'Roll 40', status: StudentStatus.absent),
    // Present
    const Student(id:'s15', name:'Priya Raj',     rollNo:'Roll 5',  status: StudentStatus.present),
    const Student(id:'s16', name:'Arun Joseph',   rollNo:'Roll 8',  status: StudentStatus.present),
    const Student(id:'s17', name:'Nisha Thomas',  rollNo:'Roll 14', status: StudentStatus.present),
    const Student(id:'s18', name:'Rohan Mathew',  rollNo:'Roll 18', status: StudentStatus.present),
    const Student(id:'s19', name:'Deepa Krishnan',rollNo:'Roll 21', status: StudentStatus.present),
    const Student(id:'s20', name:'Sajan Philip',  rollNo:'Roll 25', status: StudentStatus.present),
    const Student(id:'s21', name:'Anu Sebastian', rollNo:'Roll 29', status: StudentStatus.present),
    const Student(id:'s22', name:'Jijo George',   rollNo:'Roll 33', status: StudentStatus.present),
    const Student(id:'s23', name:'Lekha Menon',   rollNo:'Roll 36', status: StudentStatus.present),
    const Student(id:'s24', name:'Thomas Kurian', rollNo:'Roll 38', status: StudentStatus.present),
    const Student(id:'s25', name:'Bindu Varghese',rollNo:'Roll 41', status: StudentStatus.present),
    const Student(id:'s26', name:'Manu Reji',     rollNo:'Roll 43', status: StudentStatus.present),
    const Student(id:'s27', name:'Sreedev Nair',  rollNo:'Roll 2',  status: StudentStatus.present),
    const Student(id:'s28', name:'Chitra Menon',  rollNo:'Roll 6',  status: StudentStatus.present),
    const Student(id:'s29', name:'Abishek Roy',   rollNo:'Roll 10', status: StudentStatus.present),
    const Student(id:'s30', name:'Kavya Pillai',  rollNo:'Roll 16', status: StudentStatus.present),
    const Student(id:'s31', name:'Denis Mathew',  rollNo:'Roll 23', status: StudentStatus.present),
    const Student(id:'s32', name:'Fathima Salam', rollNo:'Roll 30', status: StudentStatus.present),
  ];

  static ClassAlert get sampleAlert => ClassAlert(
    id: 'a1',
    subject: 'Mathematics',
    teacher: 'Mr. Rahul',
    className: '10B',
    time: '10:00 AM',
    message: '⚠️ Class has started! Please join immediately. '
        'You will be marked absent in 5 minutes.',
    alarmEnabled: true,
    sentAt: DateTime.now(),
  );
}
