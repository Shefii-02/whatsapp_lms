import 'package:dio/dio.dart';

import '../models/announcement.dart';

class AnnouncementService {
  final Dio dio;

  AnnouncementService(this.dio);

  /// GET /announcements
  Future<List<Announcement>> fetchAll() async {
    final response = await dio.get('/api/updates');
    print(response);
    final data = response.data['data'];

    if (data == null) {
      return [];
    }

    return (data as List)
        .map(
          (item) => Announcement.fromJson(
        item as Map<String, dynamic>,
      ),
    )
        .toList();
  }

  /// GET /announcements/{id}
  Future<Announcement> fetchSingle(int id) async {
    final response = await dio.get('/api/updates/$id');

    return Announcement.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  /// POST /announcements/{id}/click
  Future<void> markClicked(int id) async {
    await dio.post('/api/updates/$id/click');
  }

  /// Optional helper
  Future<bool> hasAnnouncements() async {
    final announcements = await fetchAll();
    return announcements.isNotEmpty;
  }

  /// Optional helper
  Future<int> unreadCount() async {
    final announcements = await fetchAll();

    return announcements
        .where((announcement) => !announcement.isRead)
        .length;
  }

  /// Optional helper
  Future<List<Announcement>> unreadAnnouncements() async {
    final announcements = await fetchAll();

    return announcements
        .where((announcement) => !announcement.isRead)
        .toList();
  }

  /// Optional helper
  Future<List<Announcement>> pinnedAnnouncements() async {
    final announcements = await fetchAll();

    return announcements
        .where((announcement) => announcement.isPinned)
        .toList();
  }
}