// lib/providers/auth_provider.dart
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'service_providers.dart';

class AuthState {
  final bool isAuthenticated;
  final String? token;
  final Map<String, dynamic>? user;
  final bool isLoading;
  final bool isInitialized;
  // FIX: track whether the user is brand-new so OTP screen can route correctly
  final bool isNewUser;

  const AuthState({
    this.isAuthenticated = false,
    this.token,
    this.user,
    this.isLoading   = false,
    this.isInitialized = false,
    this.isNewUser   = false,
  });

  AuthState copyWith({
    bool?                  isAuthenticated,
    String?                token,
    Map<String, dynamic>?  user,
    bool?                  isLoading,
    bool?                  isInitialized,
    bool?                  isNewUser,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      token:           token           ?? this.token,
      user:            user            ?? this.user,
      isLoading:       isLoading       ?? this.isLoading,
      isInitialized:   isInitialized   ?? this.isInitialized,
      isNewUser:       isNewUser       ?? this.isNewUser,
    );
  }

  /// Convenience getter — user id as int (0 if not logged in)
  int get userId {
    if (user == null) return 0;
    final id = user!['id'];
    if (id == null) return 0;
    if (id is int) return id;
    return int.tryParse(id.toString()) ?? 0;
  }
}

class AuthNotifier extends Notifier<AuthState> {
  bool _initialized = false;

  @override
  AuthState build() {
    if (!_initialized) {
      _initialized = true;
      Future.microtask(_loadSession);
    }
    return const AuthState();
  }

  // ── Restore saved session on cold start ───────────────────────────────────
  Future<void> _loadSession() async {
    try {
      final prefs   = await SharedPreferences.getInstance();
      final token   = prefs.getString('auth_token');
      final userStr = prefs.getString('auth_user');

      if (token != null && userStr != null) {
        final user = jsonDecode(userStr) as Map<String, dynamic>;
        ref.read(apiServiceProvider).setToken(token);
        state = AuthState(
          isAuthenticated: true,
          token:           token,
          user:            user,
          isInitialized:   true,
          isNewUser:       false,
        );
      } else {
        state = const AuthState(isAuthenticated: false, isInitialized: true);
      }
    } catch (_) {
      state = const AuthState(isAuthenticated: false, isInitialized: true);
    }
  }

  // ── Step 1: send OTP ──────────────────────────────────────────────────────
  Future<bool> sendOtp(String phone) async {
    state = state.copyWith(isLoading: true);
    try {
      final success = await ref.read(apiServiceProvider).sendOtp(phone);
      return success;
    } catch (_) {
      return false;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  // ── Step 2: verify OTP ────────────────────────────────────────────────────
  /// Returns the full data map so the caller can inspect `isNewUser`.
  Future<Map<String, dynamic>?> verifyOtp(String phone, String code) async {
    state = state.copyWith(isLoading: true);
    try {
      final data  = await ref.read(apiServiceProvider).verifyOtp(phone, code);
      final token = data['access_token']    as String;
      final user  = data['user']     as Map<String, dynamic>;
      // FIX: server returns is_new_user; fall back to profile_complete flag
      final isNew = data['is_new_user']      == true ||
                    user['profile_complete'] == false ||
                    user['profile_complete'] == null;
      print("🔐 TOKEN SENT: $token");
      print("🔐 user: $user");
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setString('auth_user',  jsonEncode(user));

      ref.read(apiServiceProvider).setToken(token);

      state = AuthState(
        isAuthenticated: true,
        token:           token,
        user:            user,
        isInitialized:   true,
        isNewUser:       isNew,
      );

      return data;
    } catch (_) {
      state = state.copyWith(isLoading: false);
      return null;
    }
  }

  // ── Step 3: profile setup (new users only) ────────────────────────────────
  Future<bool> setupProfile({
    required String name,
    required String email,
    required String parentName,
    required String password,
    required String avatar,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final data  = await ref.read(apiServiceProvider).setupProfile(
        name:       name,
        email:      email,
        parentName: parentName,
        password:   password,
        avatar:     avatar,
      );
      final token = data['token'] as String;
      final user  = data['user']  as Map<String, dynamic>;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setString('auth_user',  jsonEncode(user));

      ref.read(apiServiceProvider).setToken(token);

      state = AuthState(
        isAuthenticated: true,
        token:           token,
        user:            user,
        isInitialized:   true,
        isNewUser:       false,
      );
      return true;
    } catch (_) {
      state = state.copyWith(isLoading: false);
      return false;
    }
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('auth_user');
    ref.read(apiServiceProvider).setToken(null);
    state = const AuthState(isAuthenticated: false, isInitialized: true);
  }

  Future<void> refreshSession() => _loadSession();
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
