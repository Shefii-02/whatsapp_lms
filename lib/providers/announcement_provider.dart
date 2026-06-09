import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/announcement.dart';
import '../services/announcement_service.dart';
import 'service_providers.dart';

/// ─────────────────────────────────────────────────────────
/// STATE
/// ─────────────────────────────────────────────────────────

class AnnouncementState {
  final List<Announcement> items;
  final bool isLoading;
  final String? error;

  const AnnouncementState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  AnnouncementState copyWith({
    List<Announcement>? items,
    bool? isLoading,
    String? error,
  }) {
    return AnnouncementState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// ─────────────────────────────────────────────────────────
/// PROVIDER
/// ─────────────────────────────────────────────────────────

final announcementProvider =
NotifierProvider<AnnouncementNotifier, AnnouncementState>(
  AnnouncementNotifier.new,
);

/// ─────────────────────────────────────────────────────────
/// NOTIFIER
/// ─────────────────────────────────────────────────────────

class AnnouncementNotifier extends Notifier<AnnouncementState> {
  AnnouncementService get _service =>
      ref.read(announcementServiceProvider);

  @override
  AnnouncementState build() {
    Future.microtask(fetchAll);

    return const AnnouncementState(
      isLoading: true,
    );
  }

  /// Load all announcements
  Future<void> fetchAll() async {
    state = state.copyWith(
      isLoading: true,
      error: null,
    );

    try {
      final announcements =
      await _service.fetchAll();

      state = state.copyWith(
        items: announcements,
        isLoading: false,
      );
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error:
        e.response?.data?['message']
            ?.toString() ??
            e.message ??
            'Failed to load announcements',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Get single announcement
  /// Backend automatically marks read
  Future<Announcement?> fetchSingle(
      int id,
      ) async {
    try {
      final announcement =
      await _service.fetchSingle(id);

      state = state.copyWith(
        items: state.items.map((item) {
          if (item.id == id) {
            return announcement;
          }
          return item;
        }).toList(),
      );

      return announcement;
    } on DioException {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Mark clicked
  Future<void> markClicked(
      int id,
      ) async {
    try {
      await _service.markClicked(id);

      state = state.copyWith(
        items: state.items.map((item) {
          if (item.id == id) {
            return item.copyWith(
              isClicked: true,
            );
          }

          return item;
        }).toList(),
      );
    } catch (_) {}
  }

  /// Refresh single item
  Future<void> refreshItem(
      int id,
      ) async {
    try {
      final updated =
      await _service.fetchSingle(id);

      state = state.copyWith(
        items: state.items.map((item) {
          if (item.id == id) {
            return updated;
          }

          return item;
        }).toList(),
      );
    } catch (_) {}
  }

  /// Add locally
  void addAnnouncement(
      Announcement announcement,
      ) {
    state = state.copyWith(
      items: [
        announcement,
        ...state.items,
      ],
    );
  }

  /// Update locally
  void updateAnnouncement(
      Announcement announcement,
      ) {
    state = state.copyWith(
      items: state.items.map((item) {
        if (item.id == announcement.id) {
          return announcement;
        }

        return item;
      }).toList(),
    );
  }

  /// Remove locally
  void removeAnnouncement(
      int id,
      ) {
    state = state.copyWith(
      items: state.items
          .where((item) => item.id != id)
          .toList(),
    );
  }

  /// Mark read locally
  void markReadLocal(
      int id,
      ) {
    state = state.copyWith(
      items: state.items.map((item) {
        if (item.id == id) {
          return item.copyWith(
            isRead: true,
          );
        }

        return item;
      }).toList(),
    );
  }

  /// Mark clicked locally
  void markClickedLocal(
      int id,
      ) {
    state = state.copyWith(
      items: state.items.map((item) {
        if (item.id == id) {
          return item.copyWith(
            isClicked: true,
          );
        }

        return item;
      }).toList(),
    );
  }

  /// Unread count
  int get unreadCount =>
      state.items.where((e) => !e.isRead).length;

  /// Read count
  int get readCount =>
      state.items.where((e) => e.isRead).length;

  /// Total count
  int get totalCount =>
      state.items.length;
}