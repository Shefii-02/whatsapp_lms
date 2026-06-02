import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'database_service.dart';
import '../providers/service_providers.dart';
import '../providers/message_provider.dart';

class SyncService {
  final Ref _ref;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isSyncing = false;

  SyncService(this._ref) {
    _startListening();
  }

  void _startListening() {
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      // Check if we have internet connection (i.e. not containing only none)
      final hasInternet = results.isNotEmpty && !results.contains(ConnectivityResult.none);
      if (hasInternet) {
        syncPendingMessages();
      }
    });
  }

  Future<void> syncPendingMessages() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final pendingList = await DatabaseService.instance.getPendingMessages();
      if (pendingList.isEmpty) {
        _isSyncing = false;
        return;
      }

      final api = _ref.read(apiServiceProvider);

      for (final m in pendingList) {
        final localId = m['id'] as String;
        final chatId = m['chatId'] as String;
        final text = m['text'] as String;
        final typeStr = m['type'] as String;
        final localPath = m['localPath'] as String?;
        final fileName = m['fileName'] as String?;
        final fileSize = m['fileSize'] as double?;

        final type = MessageType.values.firstWhere(
          (e) => e.name == typeStr,
          orElse: () => MessageType.text,
        );

        try {
          // Send message to Laravel REST API
          final serverMsg = await api.sendMessage(
            chatId: chatId,
            text: text,
            type: type,
            fileName: fileName,
            fileSize: fileSize,
            localPath: localPath,
          );

          // Update local SQLite record
          await DatabaseService.instance.updateMessageId(localId, serverMsg.id, serverMsg.status);

          // Notify Riverpod Message Notifier to reload UI state
          _ref.read(messageProvider(chatId).notifier).reloadLocalState();
        } catch (_) {
          // Individual send failed (e.g. server temporary error), skip for now
          // and let it retry on the next connectivity change.
        }
      }
    } finally {
      _isSyncing = false;
    }
  }

  void dispose() {
    _subscription?.cancel();
  }
}

// Global provider to initialize and keep SyncService alive
final syncServiceProvider = Provider<SyncService>((ref) {
  final syncService = SyncService(ref);
  ref.onDispose(() {
    syncService.dispose();
  });
  return syncService;
});
