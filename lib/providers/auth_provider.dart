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

  const AuthState({
    this.isAuthenticated = false,
    this.token,
    this.user,
    this.isLoading = false,
    this.isInitialized = false,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    String? token,
    Map<String, dynamic>? user,
    bool? isLoading,
    bool? isInitialized,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      token: token ?? this.token,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  bool _initialized = false;
  @override
  AuthState build() {
    // _loadSession();
    if (!_initialized) {
      _initialized = true;
      Future.microtask(_loadSession);
    }
    return const AuthState();
  }

  Future<void> _loadSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString('auth_token');
      final userStr = prefs.getString('auth_user');

      if (token != null && userStr != null) {
        final user = jsonDecode(userStr) as Map<String, dynamic>;

        ref.read(apiServiceProvider).setToken(token);

        state = AuthState(
          isAuthenticated: true,
          token: token,
          user: user,
          isInitialized: true,
        );
      } else {
        state = const AuthState(isAuthenticated: false, isInitialized: true);
      }
    } catch (_) {
      state = const AuthState(isAuthenticated: false, isInitialized: true);
    }
  }

  Future<bool> sendOtp(String phone) async {
    state = state.copyWith(isLoading: true);

    try {
      final success = await ref.read(apiServiceProvider).sendOtp(phone);
      state = state.copyWith(isLoading: false);
      return success;
    } catch (_) {
      state = state.copyWith(isLoading: false);
      return false;
    }
  }

  Future<bool> verifyOtp(String phone, String code) async {
    state = state.copyWith(isLoading: true);

    try {
      final data = await ref.read(apiServiceProvider).verifyOtp(phone, code);

      final token = data['token'] as String;
      final user = data['user'] as Map<String, dynamic>;

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('auth_token', token);
      await prefs.setString('auth_user', jsonEncode(user));

      ref.read(apiServiceProvider).setToken(token);

      state = AuthState(
        isAuthenticated: true,
        token: token,
        user: user,
        isInitialized: true,
      );

      return true;
    } catch (_) {
      state = state.copyWith(isLoading: false);
      return false;
    }
  }

  Future<bool> setupProfile({
    required String name,
    required String email,
    required String parentName,
    required String password,
    required String avatar,
  }) async {
    state = state.copyWith(isLoading: true);

    try {
      final data = await ref
          .read(apiServiceProvider)
          .setupProfile(
            name: name,
            email: email,
            parentName: parentName,
            password: password,
            avatar: avatar,
          );

      final token = data['token'] as String;
      final user = data['user'] as Map<String, dynamic>;

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('auth_token', token);
      await prefs.setString('auth_user', jsonEncode(user));

      ref.read(apiServiceProvider).setToken(token);

      state = AuthState(
        isAuthenticated: true,
        token: token,
        user: user,
        isInitialized: true,
      );

      return true;
    } catch (_) {
      state = state.copyWith(isLoading: false);
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('auth_token');
    await prefs.remove('auth_user');

    ref.read(apiServiceProvider).setToken(null);

    state = const AuthState(isAuthenticated: false, isInitialized: true);
  }

  Future<void> refreshSession() async {
    await _loadSession();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
