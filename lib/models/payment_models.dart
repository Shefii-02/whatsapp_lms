// lib/features/payments/models/payment_models.dart

// ─── Admission (Student) ──────────────────────────────────────────────────────

class AdmissionPayment {
  final int id;
  final int? admissionId;
  final int? studentId;
  final String? studentName;
  final int? courseId;
  final String? courseName;
  final double amount;
  final String? paymentMethod;
  final String? transactionNo;
  final String? remarks;
  final DateTime? paidAt;
  final String? receivedBy;
  final DateTime? createdAt;

  const AdmissionPayment({
    required this.id,
    this.admissionId,
    this.studentId,
    this.studentName,
    this.courseId,
    this.courseName,
    required this.amount,
    this.paymentMethod,
    this.transactionNo,
    this.remarks,
    this.paidAt,
    this.receivedBy,
    this.createdAt,
  });

  factory AdmissionPayment.fromJson(Map<String, dynamic> j) => AdmissionPayment(
        id: j['id'],
        admissionId: j['admission_id'],
        studentId: j['student_id'],
        studentName: j['student_name'],
        courseId: j['course_id'],
        courseName: j['course_name'],
        amount: (j['amount'] as num).toDouble(),
        paymentMethod: j['payment_method'],
        transactionNo: j['transaction_no'],
        remarks: j['remarks'],
        paidAt: j['paid_at'] != null ? DateTime.parse(j['paid_at']) : null,
        receivedBy: j['received_by'],
        createdAt: j['created_at'] != null ? DateTime.parse(j['created_at']) : null,
      );
}

// ─── Admission Renewal (Student pending) ─────────────────────────────────────

class AdmissionRenewal {
  final int id;
  final int? studentId;
  final String? studentName;
  final int? courseId;
  final String? courseName;
  final DateTime? currentExpiryDate;
  final DateTime? renewalFrom;
  final DateTime? renewalTo;
  final double amount;
  final double discountAmount;
  final double finalAmount;
  final DateTime? paidAt;
  final String status; // pending | paid | expired
  final String? remarks;

  const AdmissionRenewal({
    required this.id,
    this.studentId,
    this.studentName,
    this.courseId,
    this.courseName,
    this.currentExpiryDate,
    this.renewalFrom,
    this.renewalTo,
    required this.amount,
    required this.discountAmount,
    required this.finalAmount,
    this.paidAt,
    required this.status,
    this.remarks,
  });

  factory AdmissionRenewal.fromJson(Map<String, dynamic> j) => AdmissionRenewal(
        id: j['id'],
        studentId: j['student_id'],
        studentName: j['student_name'],
        courseId: j['course_id'],
        courseName: j['course_name'],
        currentExpiryDate: j['current_expiry_date'] != null
            ? DateTime.parse(j['current_expiry_date'])
            : null,
        renewalFrom: j['renewal_from'] != null ? DateTime.parse(j['renewal_from']) : null,
        renewalTo: j['renewal_to'] != null ? DateTime.parse(j['renewal_to']) : null,
        amount: (j['amount'] as num).toDouble(),
        discountAmount: (j['discount_amount'] as num).toDouble(),
        finalAmount: (j['final_amount'] as num).toDouble(),
        paidAt: j['paid_at'] != null ? DateTime.parse(j['paid_at']) : null,
        status: j['status'] ?? 'pending',
        remarks: j['remarks'],
      );

  bool get isOverdue =>
      renewalTo != null && renewalTo!.isBefore(DateTime.now()) && status == 'pending';
}

// ─── Teacher Payment ──────────────────────────────────────────────────────────

class TeacherPaymentItem {
  final int id;
  final String? courseName;
  final String? month;
  final String? calculationType;
  final int? studentCount;
  final double courseRevenue;
  final double sharePercentage;
  final double amount;
  final String? remarks;

  const TeacherPaymentItem({
    required this.id,
    this.courseName,
    this.month,
    this.calculationType,
    this.studentCount,
    required this.courseRevenue,
    required this.sharePercentage,
    required this.amount,
    this.remarks,
  });

  factory TeacherPaymentItem.fromJson(Map<String, dynamic> j) => TeacherPaymentItem(
        id: j['id'],
        courseName: j['course_name'],
        month: j['month'],
        calculationType: j['calculation_type'],
        studentCount: j['student_count'],
        courseRevenue: (j['course_revenue'] as num).toDouble(),
        sharePercentage: (j['share_percentage'] as num).toDouble(),
        amount: (j['amount'] as num).toDouble(),
        remarks: j['remarks'],
      );
}

class TeacherPayment {
  final int id;
  final int? teacherId;
  final String? teacherName;
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final int? totalClasses;
  final double grossAmount;
  final double deductionAmount;
  final String? deductionReason;
  final double amount;
  final String? paymentMethod;
  final String? transactionNo;
  final DateTime? paymentDate;
  final String? remarks;
  final String status; // pending | released
  final DateTime? paidAt;
  final String? releasedByName;
  final List<TeacherPaymentItem> items;

  const TeacherPayment({
    required this.id,
    this.teacherId,
    this.teacherName,
    this.periodStart,
    this.periodEnd,
    this.totalClasses,
    required this.grossAmount,
    required this.deductionAmount,
    this.deductionReason,
    required this.amount,
    this.paymentMethod,
    this.transactionNo,
    this.paymentDate,
    this.remarks,
    required this.status,
    this.paidAt,
    this.releasedByName,
    this.items = const [],
  });

  factory TeacherPayment.fromJson(Map<String, dynamic> j) => TeacherPayment(
        id: j['id'],
        teacherId: j['teacher_id'],
        teacherName: j['teacher_name'],
        periodStart: j['period_start'] != null ? DateTime.parse(j['period_start']) : null,
        periodEnd: j['period_end'] != null ? DateTime.parse(j['period_end']) : null,
        totalClasses: j['total_classes'],
        grossAmount: (j['gross_amount'] as num).toDouble(),
        deductionAmount: (j['deduction_amount'] as num).toDouble(),
        deductionReason: j['deduction_reason'],
        amount: (j['amount'] as num).toDouble(),
        paymentMethod: j['payment_method'],
        transactionNo: j['transaction_no'],
        paymentDate: j['payment_date'] != null ? DateTime.parse(j['payment_date']) : null,
        remarks: j['remarks'],
        status: j['status'] ?? 'pending',
        paidAt: j['paid_at'] != null ? DateTime.parse(j['paid_at']) : null,
        releasedByName: j['released_by_name'],
        items: (j['items'] as List? ?? [])
            .map((e) => TeacherPaymentItem.fromJson(e))
            .toList(),
      );
}

// ─── Staff Payment ────────────────────────────────────────────────────────────

class StaffPayment {
  final int id;
  final int? staffId;
  final String? staffName;
  final String? month;
  final String? salaryMonth;
  final double salaryAmount;
  final double bonusAmount;
  final double deductionAmount;
  final String? deductionReason;
  final double finalAmount;
  final String status; // pending | paid
  final DateTime? paidAt;
  final String? paymentMethod;
  final String? transactionNo;
  final String? paymentDate;
  final String? remarks;
  final String? releasedByName;

  const StaffPayment({
    required this.id,
    this.staffId,
    this.staffName,
    this.month,
    this.salaryMonth,
    required this.salaryAmount,
    required this.bonusAmount,
    required this.deductionAmount,
    this.deductionReason,
    required this.finalAmount,
    required this.status,
    this.paidAt,
    this.paymentMethod,
    this.transactionNo,
    this.paymentDate,
    this.remarks,
    this.releasedByName,
  });

  factory StaffPayment.fromJson(Map<String, dynamic> j) => StaffPayment(
        id: j['id'],
        staffId: j['staff_id'],
        staffName: j['staff_name'],
        month: j['month'],
        salaryMonth: j['salary_month'],
        salaryAmount: (j['salary_amount'] as num).toDouble(),
        bonusAmount: (j['bonus_amount'] as num).toDouble(),
        deductionAmount: (j['deduction_amount'] as num).toDouble(),
        deductionReason: j['deduction_reason'],
        finalAmount: (j['final_amount'] as num).toDouble(),
        status: j['status'] ?? 'pending',
        paidAt: j['paid_at'] != null ? DateTime.parse(j['paid_at']) : null,
        paymentMethod: j['payment_method'],
        transactionNo: j['transaction_no'],
        paymentDate: j['payment_date'],
        remarks: j['remarks'],
        releasedByName: j['released_by_name'],
      );
}

// ─── Receipt ──────────────────────────────────────────────────────────────────

class PaymentReceipt {
  final String receiptUrl;
  final String filename;
  final String whatsappUrl;
  final String? previewBase64;

  const PaymentReceipt({
    required this.receiptUrl,
    required this.filename,
    required this.whatsappUrl,
    this.previewBase64,
  });

  factory PaymentReceipt.fromJson(Map<String, dynamic> j) => PaymentReceipt(
        receiptUrl: j['receipt_url'],
        filename: j['filename'],
        whatsappUrl: j['whatsapp_url'],
        previewBase64: j['preview_base64'],
      );
}
