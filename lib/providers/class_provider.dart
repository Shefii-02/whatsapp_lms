// lib/providers/class_provider.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/class_model.dart';
import '../services/class_api.dart';

// ── State ──────────────────────────────────────────────────────────────────
@immutable
class ClassState {
  final List<ClassModel> classes;
  final bool loading;
  final String? error;

  const ClassState({
    this.classes = const [],
    this.loading  = false,
    this.error,
  });

  List<ClassModel> get upcoming =>
      classes.where((c) => c.isUpcoming || c.isLive).toList();

  List<ClassModel> get completed =>
      classes.where((c) => c.isCompleted).toList();

  ClassState copyWith({
    List<ClassModel>? classes,
    bool?   loading,
    String? error,
  }) =>
      ClassState(
        classes: classes ?? this.classes,
        loading: loading ?? this.loading,
        error:   error,
      );
}

// ── Provider ───────────────────────────────────────────────────────────────
final classProvider = NotifierProvider<ClassNotifier, ClassState>(
  ClassNotifier.new,
);

// ── Notifier ───────────────────────────────────────────────────────────────
class ClassNotifier extends Notifier<ClassState> {
  late final ClassApi _api;

  @override
  ClassState build() {
    _api = ref.read(classApiProvider);
    return const ClassState();
  }

  Future<void> load() async {
    state = state.copyWith(loading: true);
    try {
      final list = await _api.getTodayClasses();
      state = state.copyWith(classes: list, loading: false);
    } catch (e) {
      debugPrint('ClassNotifier.load error: $e');
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> refresh() => load();
}