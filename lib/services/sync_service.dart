// lib/services/sync_service.dart
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'database_service.dart';
import '../providers/service_providers.dart';

class SyncService {
  final Ref _ref;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isSyncing = false;

  SyncService(this._ref) {
    _startListening();
  }

  void _startListening() {
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      final hasInternet =
          results.isNotEmpty && !results.contains(ConnectivityResult.none);
      if (hasInternet) syncPendingMessages();
    });
  }

  Future<void> syncPendingMessages() async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      final pending = await DatabaseService.instance.getPendingMessages();
      if (pending.isEmpty) return;

      final api = _ref.read(apiServiceProvider);

      for (final m in pending) {
        final localId  = m['id']       as String;
        final chatId   = m['chatId']   as String;
        final text     = m['text']     as String;
        final typeStr  = m['type']     as String;
        final localPath = m['localPath'] as String?;
        final fileName  = m['fileName']  as String?;
        final fileSize  = m['fileSize']  as double?;

        final type = MessageType.values.firstWhere(
          (e) => e.name == typeStr,
          orElse: () => MessageType.text,
        );

        try {
          final serverMsg = await api.sendMessage(
            chatId:    chatId,
            text:      text,
            type:      type,
            fileName:  fileName,
            fileSize:  fileSize,
            localPath: localPath,
          );

          await DatabaseService.instance
              .updateMessageId(localId, serverMsg.id.toString(), serverMsg.status);
        } catch (_) {
          // Per-message failure — will retry on next connectivity change
        }
      }
    } finally {
      _isSyncing = false;
    }
  }

  void dispose() => _subscription?.cancel();
}

final syncServiceProvider = Provider<SyncService>((ref) {
  final svc = SyncService(ref);
  ref.onDispose(svc.dispose);
  return svc;
});
