// lib/features/payments/services/payment_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/payment_models.dart';

class PaymentService {
  final String baseUrl;
  final String token; // Sanctum bearer token

  const PaymentService({required this.baseUrl, required this.token});

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

  // ── Student ─────────────────────────────────────────────────────────────────

  Future<StudentPaymentsResponse> getStudentPayments({int? studentId}) async {
    final uri = Uri.parse('$baseUrl/api/payments/student')
        .replace(queryParameters: studentId != null ? {'student_id': '$studentId'} : null);
    final res = await http.get(uri, headers: _headers);
    _checkStatus(res);
    final body = jsonDecode(res.body)['data'];
    return StudentPaymentsResponse(
      paid: (body['paid'] as List).map((e) => AdmissionPayment.fromJson(e)).toList(),
      pending: (body['pending'] as List).map((e) => AdmissionRenewal.fromJson(e)).toList(),
    );
  }

  // ── Teacher ──────────────────────────────────────────────────────────────────

  Future<TeacherPaymentsResponse> getTeacherPayments({int? teacherId}) async {
    final uri = Uri.parse('$baseUrl/api/payments/teacher')
        .replace(queryParameters: teacherId != null ? {'teacher_id': '$teacherId'} : null);
    final res = await http.get(uri, headers: _headers);
    _checkStatus(res);
    final body = jsonDecode(res.body)['data'];
    return TeacherPaymentsResponse(
      pendingRelease: (body['pending_release'] as List)
          .map((e) => TeacherPayment.fromJson(e))
          .toList(),
      released: (body['released'] as List)
          .map((e) => TeacherPayment.fromJson(e))
          .toList(),
    );
  }

  // ── Admin ────────────────────────────────────────────────────────────────────

  Future<AdminPaymentsResponse> getAdminPayments() async {

    final res = await http.get(
      Uri.parse('$baseUrl/api/payments/admin'),
      headers: _headers,
    );
    _checkStatus(res);
    final body = jsonDecode(res.body)['data'];
    return AdminPaymentsResponse(
      pendingCollection: (body['pending_collection'] as List)
          .map((e) => AdmissionRenewal.fromJson(e))
          .toList(),
      pendingTeacherRelease: (body['pending_release']['teachers'] as List)
          .map((e) => TeacherPayment.fromJson(e))
          .toList(),
      pendingStaffRelease: (body['pending_release']['staff'] as List)
          .map((e) => StaffPayment.fromJson(e))
          .toList(),
      releasedTeachers: (body['released']['teachers'] as List)
          .map((e) => TeacherPayment.fromJson(e))
          .toList(),
      releasedStaff: (body['released']['staff'] as List)
          .map((e) => StaffPayment.fromJson(e))
          .toList(),
      collected: (body['collected'] as List)
          .map((e) => AdmissionPayment.fromJson(e))
          .toList(),
    );
  }

  // ── Release actions (admin) ──────────────────────────────────────────────────

  Future<TeacherPayment> releaseTeacherPayment(
    int id, {
    String? paymentMethod,
    String? transactionNo,
    String? remarks,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/payments/teacher/$id/release'),
      headers: _headers,
      body: jsonEncode({
        if (paymentMethod != null) 'payment_method': paymentMethod,
        if (transactionNo != null) 'transaction_no': transactionNo,
        if (remarks != null) 'remarks': remarks,
      }),
    );
    _checkStatus(res);
    return TeacherPayment.fromJson(jsonDecode(res.body)['data']);
  }

  Future<StaffPayment> releaseStaffPayment(
    int id, {
    String? paymentMethod,
    String? transactionNo,
    String? remarks,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/payments/staff/$id/release'),
      headers: _headers,
      body: jsonEncode({
        if (paymentMethod != null) 'payment_method': paymentMethod,
        if (transactionNo != null) 'transaction_no': transactionNo,
        if (remarks != null) 'remarks': remarks,
      }),
    );
    _checkStatus(res);
    return StaffPayment.fromJson(jsonDecode(res.body)['data']);
  }

  // ── Receipt + sharing ────────────────────────────────────────────────────────

  Future<PaymentReceipt> getReceipt(String type, int id) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/payments/receipt/$type/$id'),
      headers: _headers,
    );
    _checkStatus(res);
    return PaymentReceipt.fromJson(jsonDecode(res.body)['data']);
  }

  /// Downloads the PDF to the device's temp directory and returns the local [File].
  Future<File> downloadReceiptFile(PaymentReceipt receipt) async {
    final res = await http.get(Uri.parse(receipt.receiptUrl));
    if (res.statusCode != 200) throw Exception('Failed to download receipt');
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${receipt.filename}');
    await file.writeAsBytes(res.bodyBytes);
    return file;
  }

  /// Opens WhatsApp with a pre-filled message that includes the receipt URL.
  /// The user picks the contact themselves — no API key needed.
  Future<void> shareViaWhatsApp(PaymentReceipt receipt) async {
    final uri = Uri.parse(receipt.whatsappUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('WhatsApp is not installed on this device.');
    }
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  void _checkStatus(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      final msg = _tryParseMessage(res.body);
      throw Exception(msg ?? 'HTTP ${res.statusCode}');
    }
  }

  String? _tryParseMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded['message'];
    } catch (_) {
      return null;
    }
  }
}

// ─── Response wrappers ────────────────────────────────────────────────────────

class StudentPaymentsResponse {
  final List<AdmissionPayment> paid;
  final List<AdmissionRenewal> pending;
  const StudentPaymentsResponse({required this.paid, required this.pending});
}

class TeacherPaymentsResponse {
  final List<TeacherPayment> pendingRelease;
  final List<TeacherPayment> released;
  const TeacherPaymentsResponse({required this.pendingRelease, required this.released});
}

class AdminPaymentsResponse {
  final List<AdmissionRenewal> pendingCollection;
  final List<TeacherPayment> pendingTeacherRelease;
  final List<StaffPayment> pendingStaffRelease;
  final List<TeacherPayment> releasedTeachers;
  final List<StaffPayment> releasedStaff;
  final List<AdmissionPayment> collected;

  const AdminPaymentsResponse({
    required this.pendingCollection,
    required this.pendingTeacherRelease,
    required this.pendingStaffRelease,
    required this.releasedTeachers,
    required this.releasedStaff,
    required this.collected,
  });
}
