// lib/services/websocket_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../config/app_config.dart';

typedef WebSocketEventCallback = void Function(
    String event, String channel, Map<String, dynamic> data);

class WebSocketService {
  WebSocketChannel? _channel;
  bool              _isConnected  = false;
  bool              _isConnecting = false;
  final Set<String>                   _subscribedChannels = {};
  final List<WebSocketEventCallback>  _listeners          = [];
  Timer? _reconnectTimer;
  Timer? _pingTimer;

  bool get isConnected => _isConnected;

  final _connectionStateCtrl = StreamController<bool>.broadcast();
  Stream<bool> get connectionStateStream => _connectionStateCtrl.stream;

  // ── Connect ───────────────────────────────────────────────────────────────
  void connect() {
    if (_isConnected || _isConnecting) return;
    _isConnecting = true;
    try {
      _channel = WebSocketChannel.connect(Uri.parse(AppConfig.reverbWsUrl));
      _channel!.stream.listen(
        (msg) => _onMessageReceived(msg as String),
        onDone:  _onConnectionClosed,
        onError: _onConnectionError,
      );
    } catch (_) {
      _isConnecting = false;
      _scheduleReconnect();
    }
  }

  void disconnect() {
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    _channel?.sink.close();
    _isConnected  = false;
    _isConnecting = false;
    _subscribedChannels.clear();
    _connectionStateCtrl.add(false);
  }

  // ── Channel subscribe / unsubscribe ───────────────────────────────────────
  void subscribe(String channelName) {
    _subscribedChannels.add(channelName);
    if (_isConnected) {
      _send({'event': 'pusher:subscribe', 'data': {'channel': channelName}});
    }
  }

  void unsubscribe(String channelName) {
    _subscribedChannels.remove(channelName);
    if (_isConnected) {
      _send({'event': 'pusher:unsubscribe', 'data': {'channel': channelName}});
    }
  }

  // ── Listeners ─────────────────────────────────────────────────────────────
  void addListener(WebSocketEventCallback cb)    => _listeners.add(cb);
  void removeListener(WebSocketEventCallback cb) => _listeners.remove(cb);

  // ── Internals ─────────────────────────────────────────────────────────────
  void _send(Map<String, dynamic> payload) {
    if (_channel != null && _isConnected) {
      _channel!.sink.add(jsonEncode(payload));
    }
  }

  void _onMessageReceived(String raw) {
    try {
      final dataMap = jsonDecode(raw) as Map<String, dynamic>;
      final event   = dataMap['event'] as String?;
      if (event == null) return;

      if (event == 'pusher:connection_established') {
        _isConnected  = true;
        _isConnecting = false;
        _connectionStateCtrl.add(true);
        _startPingCycle();
        _resubscribeAll();
        return;
      }
      if (event == 'pusher:ping') { _send({'event': 'pusher:pong'}); return; }
      if (event == 'pusher:error') return;

      final channel  = dataMap['channel'] as String? ?? '';
      dynamic ed     = dataMap['data'];
      Map<String, dynamic> parsed = {};
      if (ed is String) {
        try { parsed = jsonDecode(ed) as Map<String, dynamic>; } catch (_) {}
      } else if (ed is Map<String, dynamic>) {
        parsed = ed;
      }

      for (final l in List.of(_listeners)) {
        l(event, channel, parsed);
      }
    } catch (_) {}
  }

  void _onConnectionClosed() {
    _isConnected  = false;
    _isConnecting = false;
    _connectionStateCtrl.add(false);
    _pingTimer?.cancel();
    _scheduleReconnect();
  }

  void _onConnectionError(dynamic _) {
    _isConnected  = false;
    _isConnecting = false;
    _connectionStateCtrl.add(false);
    _channel?.sink.close();
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), connect);
  }

  void _startPingCycle() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 45), (_) {
      if (_isConnected) _send({'event': 'pusher:ping'});
    });
  }

  void _resubscribeAll() {
    for (final ch in _subscribedChannels) {
      _send({'event': 'pusher:subscribe', 'data': {'channel': ch}});
    }
  }
}
