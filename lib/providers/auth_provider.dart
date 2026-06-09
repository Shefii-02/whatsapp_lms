// lib/providers/auth_provider.dart

import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'reverb_service_provider.dart';

import 'service_providers.dart';

class AuthState {
  final bool isAuthenticated;
  final String? token;
  final Map<String, dynamic>? user;
  final bool isLoading;
  final bool isInitialized;
  final bool isNewUser;

  const AuthState({
    this.isAuthenticated = false,
    this.token,
    this.user,
    this.isLoading = false,
    this.isInitialized = false,
    this.isNewUser = false,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    String? token,
    Map<String, dynamic>? user,
    bool? isLoading,
    bool? isInitialized,
    bool? isNewUser,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      token: token ?? this.token,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
      isNewUser: isNewUser ?? this.isNewUser,
    );
  }

  /// Convenience: patch only specific user fields without replacing the whole map.
  AuthState patchUser(Map<String, dynamic> patch) {
    final updated = Map<String, dynamic>.from(user ?? {})..addAll(patch);
    return copyWith(user: updated);
  }

  int get userId {
    if (user == null) return 0;

    final id = user!['id'];

    if (id == null) return 0;

    if (id is int) return id;

    return int.tryParse(id.toString()) ?? 0;
  }

  String get userRole => user?['role'] as String? ?? 'student';
}

class AuthNotifier extends Notifier<AuthState> {
  bool _initialized = false;

  @override
  AuthState build() {
    // Register global unauthorized handler
    ref.read(apiServiceProvider).onUnauthorized = () {
      logout();
    };

    if (!_initialized) {
      _initialized = true;
      Future.microtask(_loadSession);
    }

    return const AuthState();
  }

  // ─────────────────────────────────────────────
  // LOAD SESSION
  // ─────────────────────────────────────────────

  Future<void> _loadSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString('auth_token');

      final refreshToken = prefs.getString('refresh_token');

      final userStr = prefs.getString('auth_user');

      // Old login users:
      // token exists but refresh token missing
      if (token != null && refreshToken == null) {
        await prefs.clear();

        state = const AuthState(
          isAuthenticated: false,
          isInitialized: true,
        );

        return;
      }

      if (token != null && userStr != null) {
        final user = jsonDecode(userStr) as Map<String, dynamic>;

        ref.read(apiServiceProvider).setToken(token);

        state = AuthState(
          isAuthenticated: true,
          token: token,
          user: user,
          isInitialized: true,
          isNewUser: false,
        );

        return;
      }

      state = const AuthState(
        isAuthenticated: false,
        isInitialized: true,
      );
    } catch (e) {
      print(
        '❌ Session restore failed: $e',
      );

      state = const AuthState(
        isAuthenticated: false,
        isInitialized: true,
      );
    }
  }

  // ─────────────────────────────────────────────
  // SEND OTP
  // ─────────────────────────────────────────────

  Future<bool> sendOtp(String phone) async {
    state = state.copyWith(
      isLoading: true,
    );

    try {
      return await ref.read(apiServiceProvider).sendOtp(phone);
    } catch (_) {
      return false;
    } finally {
      state = state.copyWith(
        isLoading: false,
      );
    }
  }

  // ─────────────────────────────────────────────
  // VERIFY OTP
  // ─────────────────────────────────────────────

  Future<Map<String, dynamic>?> verifyOtp(
    String phone,
    String code,
  ) async {
    state = state.copyWith(
      isLoading: true,
    );

    try {
      final data = await ref.read(apiServiceProvider).verifyOtp(
            phone,
            code,
          );

      final token = data['access_token'] as String;

      final refreshToken = data['refresh_token'] as String?;

      final user = data['user'] as Map<String, dynamic>;

      final isNew = data['is_new_user'] == true ||
          user['profile_complete'] == false ||
          user['profile_complete'] == null;

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'auth_token',
        token,
      );

      if (refreshToken != null) {
        await prefs.setString(
          'refresh_token',
          refreshToken,
        );
      }

      await prefs.setString(
        'auth_user',
        jsonEncode(user),
      );

      await prefs.setInt(
        'access_token_expiry',
        data['expires_in'] ?? 0,
      );

      ref.read(apiServiceProvider).setToken(token);

      state = AuthState(
        isAuthenticated: true,
        token: token,
        user: user,
        isInitialized: true,
        isNewUser: isNew,
      );

      return data;
    } catch (e) {
      print(
        '❌ Verify OTP failed: $e',
      );

      state = state.copyWith(
        isLoading: false,
      );

      return null;
    }
  }

  // ─────────────────────────────────────────────
  // PROFILE SETUP
  // ─────────────────────────────────────────────

  Future<bool> setupProfile({
    required String name,
    required String email,
    required String parentName,
    required String password,
    required String avatar,
  }) async {
    state = state.copyWith(
      isLoading: true,
    );

    try {
      final data = await ref.read(apiServiceProvider).setupProfile(
            name: name,
            email: email,
            parentName: parentName,
            password: password,
            avatar: avatar,
          );

      final token = data['token'] as String;

      final user = data['user'] as Map<String, dynamic>;

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'auth_token',
        token,
      );

      await prefs.setString(
        'auth_user',
        jsonEncode(user),
      );

      ref.read(apiServiceProvider).setToken(token);

      state = AuthState(
        isAuthenticated: true,
        token: token,
        user: user,
        isInitialized: true,
        isNewUser: false,
      );

      return true;
    } catch (e) {
      print(
        '❌ Setup profile failed: $e',
      );

      state = state.copyWith(
        isLoading: false,
      );

      return false;
    }
  }


  // ─────────────────────────────────────────────
  // UPDATE PROFILE (name / about / avatar)
  // ─────────────────────────────────────────────

  Future<void> updateProfile({
    String? name,
    String? about,
    String? avatar,
    String? parentName,
  }) async {
    final patch = <String, dynamic>{};
    if (name       != null) patch['name']        = name;
    if (about      != null) patch['about']        = about;
    if (avatar     != null) patch['avatar']       = avatar;
    if (parentName != null) patch['parent_name']  = parentName;
    if (patch.isEmpty) return;

    // Optimistic update — UI reflects change immediately
    state = state.patchUser(patch);

    try {
      final updated = await ref.read(apiServiceProvider).updateProfile(patch);
      state = state.patchUser(updated);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_user', jsonEncode(state.user));
    } catch (e) {
      debugPrint('❌ Update profile failed: $e');
      await _reloadUserFromPrefs(); // revert optimistic update
      rethrow;
    }
  }
  // Future<void> updateProfile({
  //   String? name,
  //   String? about,
  //   String? avatar,
  //   String? parentName,
  // }) async {
  //   final patch = <String, dynamic>{};
  //   if (name   != null) patch['name']   = name;
  //   if (about  != null) patch['about']  = about;
  //   if (avatar != null) patch['avatar'] = avatar;
  //   if (parentName != null) patch['parent_name'] = parentName;
  //   if (patch.isEmpty) return;
  //
  //   // Optimistic update
  //   state = state.patchUser(patch);
  //
  //   try {
  //     final updated = await ref
  //         .read(apiServiceProvider)
  //         .updateProfile(patch);
  //
  //     // Merge server response back
  //     state = state.patchUser(updated);
  //
  //     // Persist
  //     final prefs = await SharedPreferences.getInstance();
  //     await prefs.setString('auth_user', jsonEncode(state.user));
  //   } catch (e) {
  //     debugPrint('❌ Update profile failed: $e');
  //     // Revert optimistic update by reloading from prefs
  //     await _reloadUserFromPrefs();
  //     rethrow;
  //   }
  // }

  // ─────────────────────────────────────────────
  // UPDATE EMAIL
  // ─────────────────────────────────────────────

  Future<void> updateEmail(String email) async {
    await ref.read(apiServiceProvider).updateEmail(email);

    // Update local state
    state = state.patchUser({'email': email});

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_user', jsonEncode(state.user));
  }

  // ─────────────────────────────────────────────
  // DELETE ACCOUNT
  // ─────────────────────────────────────────────

  Future<void> deleteAccount() async {
    await ref.read(apiServiceProvider).deleteAccount();
    await _clearSession();
  }


  // ─────────────────────────────────────────────
  // LOGOUT
  // ─────────────────────────────────────────────

  Future<void> logout() async {
    try {
      ref.read(reverbServiceProvider).disconnect();
    } catch (_) {}

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('auth_token');
    await prefs.remove('refresh_token');
    await prefs.remove('auth_user');
    await prefs.remove(
      'access_token_expiry',
    );

    ref.read(apiServiceProvider).setToken(null);

    state = const AuthState(
      isAuthenticated: false,
      isInitialized: true,
      isNewUser: false,
    );

    print('🚪 User logged out');
  }

  // ─────────────────────────────────────────────
  // REFRESH SESSION
  // ─────────────────────────────────────────────

  Future<void> refreshSession() async {
    await _loadSession();
  }

  // ─────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────

  bool get isLoggedIn => state.isAuthenticated && state.token != null;

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('refresh_token');
    await prefs.remove('auth_user');
    await prefs.remove('access_token_expiry');

    ref.read(apiServiceProvider).setToken(null);

    state = const AuthState(
      isAuthenticated: false,
      isInitialized:   true,
      isNewUser:       false,
    );
  }

  Future<void> _reloadUserFromPrefs() async {
    try {
      final prefs   = await SharedPreferences.getInstance();
      final userStr = prefs.getString('auth_user');
      if (userStr != null) {
        state = state.copyWith(user: jsonDecode(userStr));
      }
    } catch (_) {}
  }
}


final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
