// lib/services/settings_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

class AppLinks {
  final String privacyUrl;
  final String termsUrl;
  final String communityUrl;
  final String supportUrl;

  const AppLinks({
    required this.privacyUrl,
    required this.termsUrl,
    required this.communityUrl,
    required this.supportUrl,
  });

  factory AppLinks.fromJson(Map<String, dynamic> j) => AppLinks(
        privacyUrl:   j['privacy_url'],
        termsUrl:     j['terms_url'],
        communityUrl: j['community_url'],
        supportUrl:   j['support_url'],
      );
}

class DeviceSession {
  final int id;
  final String name;
  final DateTime? lastUsedAt;
  final bool isCurrent;

  const DeviceSession({
    required this.id,
    required this.name,
    this.lastUsedAt,
    required this.isCurrent,
  });

  factory DeviceSession.fromJson(Map<String, dynamic> j) => DeviceSession(
        id:          j['id'],
        name:        j['name'] ?? 'Unknown Device',
        lastUsedAt:  j['last_used_at'] != null ? DateTime.parse(j['last_used_at']) : null,
        isCurrent:   j['is_current'] == true,
      );
}

class SettingsService {
  final String baseUrl;
  final String Function() tokenGetter;

  const SettingsService({required this.baseUrl, required this.tokenGetter});

  Map<String, String> get _h => {
        'Authorization': 'Bearer ${tokenGetter()}',
        'Accept':        'application/json',
        'Content-Type':  'application/json',
      };

  // ── Profile ────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getProfile() async {
    final res = await http.get(Uri.parse('$baseUrl/api/settings/profile'), headers: _h);
    _check(res);
    return jsonDecode(res.body)['data'];
  }

  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? about,
    String? avatar,
  }) async {
    final body = <String, dynamic>{};
    if (name   != null) body['name']   = name;
    if (about  != null) body['about']  = about;
    if (avatar != null) body['avatar'] = avatar;

    final res = await http.put(
      Uri.parse('$baseUrl/api/settings/profile'),
      headers: _h,
      body: jsonEncode(body),
    );
    _check(res);
    return jsonDecode(res.body)['data'];
  }

  // ── Devices ────────────────────────────────────────────────────────────────

  Future<List<DeviceSession>> getDevices() async {
    final res = await http.get(Uri.parse('$baseUrl/api/settings/devices'), headers: _h);
    _check(res);
    return (jsonDecode(res.body)['data'] as List)
        .map((e) => DeviceSession.fromJson(e))
        .toList();
  }

  Future<void> revokeDevice(int tokenId) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/api/settings/devices/$tokenId'),
      headers: _h,
    );
    _check(res);
  }

  // ── Account ────────────────────────────────────────────────────────────────

  Future<void> updateEmail(String email) async {
    final res = await http.put(
      Uri.parse('$baseUrl/api/settings/account/email'),
      headers: _h,
      body: jsonEncode({'email': email}),
    );
    _check(res);
  }

  Future<void> deleteAccount() async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/settings/account/delete'),
      headers: _h,
    );
    _check(res);
  }

  // ── Logout ────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    try {
      await http.post(Uri.parse('$baseUrl/api/auth/logout'), headers: _h);
    } catch (_) {
      // Even if network fails, local session will be cleared
    }
  }

  Future<void> logoutAll() async {
    try {
      await http.post(Uri.parse('$baseUrl/api/auth/logout-all'), headers: _h);
    } catch (_) {}
  }

  // ── Links ─────────────────────────────────────────────────────────────────

  Future<AppLinks> getLinks() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/settings/links'),
      headers: {'Accept': 'application/json'},
    );
    _check(res);
    return AppLinks.fromJson(jsonDecode(res.body)['data']);
  }

  // ── Helper ────────────────────────────────────────────────────────────────

  void _check(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      String? msg;
      try { msg = jsonDecode(res.body)['message']; } catch (_) {}
      throw Exception(msg ?? 'HTTP ${res.statusCode}');
    }
  }
}
