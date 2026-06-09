// lib/providers/service_providers.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/api_service.dart';
import '../services/announcement_service.dart';
import '../services/websocket_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

final announcementServiceProvider =
Provider<AnnouncementService>((ref) {
  final apiService = ref.watch(apiServiceProvider);

  return AnnouncementService(apiService.dio);
});

final webSocketServiceProvider = Provider<WebSocketService>((ref) {
  ref.keepAlive();

  final service = WebSocketService();
  service.connect();

  ref.onDispose(service.disconnect);

  return service;
});