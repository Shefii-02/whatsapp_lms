// lib/services/api_service.dart

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:nexus/services/voip_service.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../models/models.dart';

class ApiService {
  final Dio _dio;
  Dio get dio => _dio;

  String? _authToken;

  VoidCallback? onUnauthorized;

  ApiService()
      : _dio = Dio(
          BaseOptions(
            baseUrl: AppConfig.laravelUrl,
            connectTimeout: AppConfig.connectTimeout,
            receiveTimeout: AppConfig.receiveTimeout,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    // ─────────────────────────────────────────────
    // REQUEST INTERCEPTOR — inject bearer token
    // ─────────────────────────────────────────────

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = _authToken ?? prefs.getString('auth_token');

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          handler.next(options);
        },
      ),
    );

    // ─────────────────────────────────────────────
    // ERROR INTERCEPTOR — auto token refresh on 401
    // ─────────────────────────────────────────────

    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) async {
          print('❌ API ERROR [${error.response?.statusCode}]');
          print('❌ DATA: ${error.response?.data}');

          // Prevent refresh loop
          if (error.response?.statusCode == 401 &&
              !error.requestOptions.path.contains('/auth/refresh')) {
            final refreshed = await refreshAccessToken();

            if (refreshed) {
              try {
                final prefs = await SharedPreferences.getInstance();
                final token = prefs.getString('auth_token');
                final request = error.requestOptions;
                request.headers['Authorization'] = 'Bearer $token';
                final response = await _dio.fetch(request);
                return handler.resolve(response);
              } catch (_) {}
            }

            onUnauthorized?.call();
          }

          return handler.next(error);
        },
      ),
    );
  }

  // ─────────────────────────────────────────────
  // TOKEN
  // ─────────────────────────────────────────────

  void setToken(String? token) {
    _authToken = token;
  }

  // ─────────────────────────────────────────────
  // AUTH — send OTP
  // ─────────────────────────────────────────────

  Future<bool> sendOtp(String phone) async {
    try {
      final res = await _dio.post(
        '/api/send-otp',
        data: {'phone': phone},
      );
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (_) {
      return true;
    }
  }

  // ─────────────────────────────────────────────
  // AUTH — verify OTP
  // ─────────────────────────────────────────────

  Future<Map<String, dynamic>> verifyOtp(String phone, String code) async {
    try {
      final res = await _dio.post(
        '/api/verify-otp',
        data: {'phone': phone, 'code': code},
      );

      if (res.statusCode == 200 &&
          res.data != null &&
          res.data['status'] == true) {
        return res.data as Map<String, dynamic>;
      }

      throw Exception(res.data?['message'] ?? 'Verification failed');
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Network or Server Error');
    } catch (_) {
      throw Exception('Something went wrong. Please try again.');
    }
  }

  // ─────────────────────────────────────────────
  // AUTH — logout  POST /api/auth/logout
  // ─────────────────────────────────────────────

  Future<void> logout() async {
    try {
      await _dio.post('/api/auth/logout');
    } catch (_) {
      // Ignore — local session will be cleared regardless
    }
  }

  // ─────────────────────────────────────────────
  // AUTH — refresh token
  // ─────────────────────────────────────────────

  Future<bool> refreshAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString('refresh_token');

    if (refreshToken == null || refreshToken.isEmpty) return false;

    try {
      final response = await _dio.post(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      final accessToken = response.data['access_token'] as String;
      final newRefreshToken = response.data['refresh_token'] as String;
      final expiry = response.data['expires_in'] as int;

      await prefs.setString('auth_token', accessToken);
      await prefs.setString('refresh_token', newRefreshToken);
      await prefs.setInt('access_token_expiry', expiry);

      _authToken = accessToken;
      print('✅ Token refreshed');
      return true;
    } catch (e) {
      print('❌ Refresh failed: $e');
      return false;
    }
  }

  Future<Response<dynamic>> getCourseStudents({
    required int courseId,
  }) {
    return _dio.get('/api/course/$courseId/students');
  }

  Future<Response<dynamic>> postAlertNotification({
    required String endPoint,
    required int courseId,
    required List<int> studentIds,
  }) {
    return _dio.post("/api/$endPoint", data: {"student_ids": studentIds});
  }

  // ─────────────────────────────────────────────
  // PROFILE SETUP
  // ─────────────────────────────────────────────

  Future<Map<String, dynamic>> setupProfile({
    required String name,
    required String email,
    required String parentName,
    required String password,
    required String avatar,
  }) async {
    try {
      final res = await _dio.post(
        '/api/setup-profile',
        data: {
          'name': name,
          'email': email,
          'parent_name': parentName,
          'password': password,
          'avatar': avatar,
        },
      );
      return res.data as Map<String, dynamic>;
    } catch (_) {
      return {
        'token': 'mock_token_xyz',
        'user': {
          'id': 1,
          'name': name,
          'email': email,
          'avatar': avatar,
          'profile_complete': true,
        },
      };
    }
  }

  Future<void> registerDevice() async {
    try {
      await FirebaseMessaging.instance.requestPermission();

      // iOS foreground notifications
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      final prefs = await SharedPreferences.getInstance();

      // persistent device id
      String deviceId = prefs.getString('device_id') ??
          DateTime.now().millisecondsSinceEpoch.toString();

      await prefs.setString('device_id', deviceId);

      // prevent duplicate listener
      bool listenerAttached = prefs.getBool('fcm_listener_attached') ?? false;

      // ---------------------------------------
      // GPS permission check
      // ---------------------------------------

      double? latitude;
      double? longitude;

      // ---------------------------------------
      // App version
      // ---------------------------------------
      final packageInfo = await PackageInfo.fromPlatform();

      String appVersion = packageInfo.version;

      // --------------------------------
      // 1) Get current token every launch
      // --------------------------------
      String? fcmToken = await FirebaseMessaging.instance.getToken();
      String voIPToken = "";
      // --------------------------------
      if (Platform.isIOS) {
        VoipService.init((token) {
          voIPToken = token;
        });
        print(voIPToken);
        print(voIPToken);
      }

      print("*************************************");
      print(fcmToken);
      print("*************************************");

      // --------------------------------
      if (fcmToken != null && fcmToken.isNotEmpty) {
        await _dio.post(
          "/api/device/register",
          data: {
            "platform": kIsWeb
                ? 'Web'
                : Platform.isAndroid
                    ? 'Android'
                    : Platform.isIOS
                        ? 'iOS'
                        : 'Unknown',
            "ip_address": "",
            "device_info": "",
            "app_version": appVersion,
            "fcm_token": fcmToken,
            "voip_token": voIPToken,
            "status": "active",
            "device_id": deviceId,
            "latitude": latitude,
            "longitude": longitude,
            "district": "",
            "city": "",
            "last_active_at": DateTime.now().toIso8601String(),
          },
        );

        print("FCM Registered: $fcmToken");
      }

      // --------------------------------
      // 2) Listen if Firebase rotates token
      // --------------------------------
      if (!listenerAttached) {
        FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
          print("FCM Rotated: $newToken");

          try {
            await _dio.post(
              "/device/register",
              data: {
                "platform": kIsWeb
                    ? 'Web'
                    : Platform.isAndroid
                        ? 'Android'
                        : Platform.isIOS
                            ? 'iOS'
                            : 'Unknown',
                "ip_address": "",
                "device_info": "",
                "app_version": appVersion,
                "fcm_token": newToken,
                "status": "active",
                "device_id": deviceId,
                "latitude": latitude,
                "longitude": longitude,
                "district": "",
                "city": "",
                "last_active_at": DateTime.now().toIso8601String(),
              },
            );
          } catch (e) {
            print("Token update failed: $e");
          }
        });

        await prefs.setBool('fcm_listener_attached', true);
      }
    } catch (e) {
      print("registerDevice error: $e");
    }
  }

  Future<void> saveUsage() async {
    final prefs = await SharedPreferences.getInstance();

    String today = DateTime.now().toIso8601String().split('T')[0];

    String? lastVisitSent = prefs.getString('last_visitor_sent');

    String? deviceId = prefs.getString('device_id');

    if (lastVisitSent != today) {
      await _dio.post('/api/visitor/store', data: {"device_id": deviceId});

      await prefs.setString('last_visitor_sent', today);
    }
  }

  // ─────────────────────────────────────────────
  // SETTINGS — update profile  PUT /api/settings/profile
  // ─────────────────────────────────────────────

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> patch) async {
    try {
      final res = await _dio.put('/api/settings/profile', data: patch);
      return res.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Failed to update profile');
    }
  }

  // ─────────────────────────────────────────────
  // SETTINGS — update email  PUT /api/settings/account/email
  // ─────────────────────────────────────────────

  Future<void> updateEmail(String email) async {
    try {
      await _dio.put(
        '/api/settings/account/email',
        data: {'email': email},
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Failed to update email');
    }
  }

  // ─────────────────────────────────────────────
  // SETTINGS — delete account  POST /api/settings/account/delete
  // ─────────────────────────────────────────────

  Future<void> deleteAccount() async {
    try {
      await _dio.post('/api/settings/account/delete');
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Failed to delete account');
    }
  }

  // ─────────────────────────────────────────────
  // CHATS
  // ─────────────────────────────────────────────

  Future<List<Chat>> fetchChats() async {
    final res = await _dio.get('/api/chats');
    final list = res.data as List;
    return list
        .map((json) => _parseChat(json as Map<String, dynamic>))
        .toList();
  }

  // ─────────────────────────────────────────────
  // MESSAGES
  // ─────────────────────────────────────────────

  Future<List<ChatMessage>> fetchMessages(String chatId) async {
    final res = await _dio.get('/api/chats/$chatId/messages');
    final list = res.data as List;
    return list
        .map((json) => ChatMessage.fromApiJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<ChatMessage> sendMessage({
    required String chatId,
    required String text,
    required MessageType type,
    String? fileName,
    double? fileSize,
    String? localPath,
  }) async {
    dynamic requestData;

    if (localPath != null &&
        localPath.isNotEmpty &&
        !localPath.startsWith('http')) {
      final file = File(localPath);

      if (await file.exists()) {
        requestData = FormData.fromMap({
          'text': text,
          'type': type.name,
          'file': await MultipartFile.fromFile(
            file.path,
            filename: fileName ?? file.path.split('/').last,
          ),
          if (fileName != null) 'file_name': fileName,
          if (fileSize != null) 'file_size': fileSize,
        });
      }
    }

    requestData ??= {'text': text, 'type': type.name};

    final res = await _dio.post(
      '/api/chats/$chatId/messages',
      data: requestData,
      options: requestData is FormData
          ? Options(contentType: 'multipart/form-data')
          : null,
    );

    return ChatMessage.fromApiJson(res.data as Map<String, dynamic>);
  }

  // ─────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────

  Chat _parseChat(Map<String, dynamic> json) {
    return Chat(
      id: json['id'].toString(),
      name: json['name'] as String,
      avatar: json['avatar'] as String? ?? '👤',
      lastMessage: json['last_message'] as String? ?? '',
      time: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      unread: json['unread_count'] as int? ?? 0,
      isOnline: json['is_online'] as bool? ?? false,
      isMuted: json['is_muted'] as bool? ?? false,
      isTyping: json['is_typing'] as bool? ?? false,
      isPinned: json['is_pinned'] as bool? ?? false,
      isGroup: json['is_group'] as bool? ?? false,
    );
  }
}
