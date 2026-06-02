import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../config/api_config.dart';

typedef WebSocketEventCallback = void Function(String event, String channel, Map<String, dynamic> data);

class WebSocketService {
  WebSocketChannel? _channel;
  bool _isConnected = false;
  bool _isConnecting = false;
  final Set<String> _subscribedChannels = {};
  final List<WebSocketEventCallback> _listeners = [];
  Timer? _reconnectTimer;
  Timer? _pingTimer;

  bool get isConnected => _isConnected;

  // Stream controller to broadcast connectivity changes
  final StreamController<bool> _connectionStateController = StreamController<bool>.broadcast();
  Stream<bool> get connectionStateStream => _connectionStateController.stream;

  // ── Connection logic ──────────────────────────────────────────────────────

  void connect() {
    if (_isConnected || _isConnecting) return;
    _isConnecting = true;

    try {
      final wsUrl = Uri.parse(ApiConfig.reverbWsUrl);
      _channel = WebSocketChannel.connect(wsUrl);

      _channel!.stream.listen(
        (message) => _onMessageReceived(message as String),
        onDone: _onConnectionClosed,
        onError: (error) => _onConnectionError(error),
      );
    } catch (e) {
      _isConnecting = false;
      _scheduleReconnect();
    }
  }

  void disconnect() {
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    _channel?.sink.close();
    _isConnected = false;
    _isConnecting = false;
    _subscribedChannels.clear();
    _connectionStateController.add(false);
  }

  // ── Channel Subscriptions ─────────────────────────────────────────────────

  void subscribe(String channelName) {
    _subscribedChannels.add(channelName);
    if (_isConnected) {
      final payload = {
        'event': 'pusher:subscribe',
        'data': {
          'channel': channelName,
        }
      };
      _sendPayload(payload);
    }
  }

  void unsubscribe(String channelName) {
    _subscribedChannels.remove(channelName);
    if (_isConnected) {
      final payload = {
        'event': 'pusher:unsubscribe',
        'data': {
          'channel': channelName,
        }
      };
      _sendPayload(payload);
    }
  }

  // ── Listener Registration ─────────────────────────────────────────────────

  void addListener(WebSocketEventCallback callback) {
    _listeners.add(callback);
  }

  void removeListener(WebSocketEventCallback callback) {
    _listeners.remove(callback);
  }

  // ── Internal Helpers ──────────────────────────────────────────────────────

  void _sendPayload(Map<String, dynamic> payload) {
    if (_channel != null && _isConnected) {
      _channel!.sink.add(jsonEncode(payload));
    }
  }

  void _onMessageReceived(String rawMessage) {
    try {
      final Map<String, dynamic> dataMap = jsonDecode(rawMessage);
      final event = dataMap['event'] as String?;
      final channel = dataMap['channel'] as String? ?? '';
      
      if (event == null) return;

      // Handle Pusher system events
      if (event == 'pusher:connection_established') {
        _isConnected = true;
        _isConnecting = false;
        _connectionStateController.add(true);
        _startPingCycle();
        _resubscribeToChannels();
        return;
      }

      if (event == 'pusher:ping') {
        _sendPayload({'event': 'pusher:pong'});
        return;
      }

      if (event == 'pusher:error') {
        return;
      }

      // Parse payload data (Pusher sends data property as a JSON string)
      dynamic eventData = dataMap['data'];
      Map<String, dynamic> parsedData = {};
      if (eventData is String) {
        try {
          parsedData = jsonDecode(eventData) as Map<String, dynamic>;
        } catch (_) {}
      } else if (eventData is Map<String, dynamic>) {
        parsedData = eventData;
      }

      // Notify external listeners
      for (final listener in List.of(_listeners)) {
        listener(event, channel, parsedData);
      }
    } catch (_) {}
  }

  void _onConnectionClosed() {
    _isConnected = false;
    _isConnecting = false;
    _connectionStateController.add(false);
    _pingTimer?.cancel();
    _scheduleReconnect();
  }

  void _onConnectionError(dynamic error) {
    _isConnected = false;
    _isConnecting = false;
    _connectionStateController.add(false);
    _channel?.sink.close();
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      connect();
    });
  }

  void _startPingCycle() {
    _pingTimer?.cancel();
    // Reverb expects a ping every 30-120 seconds to keep connection alive
    _pingTimer = Timer.periodic(const Duration(seconds: 45), (timer) {
      if (_isConnected) {
        _sendPayload({'event': 'pusher:ping'});
      }
    });
  }

  void _resubscribeToChannels() {
    for (final channel in _subscribedChannels) {
      final payload = {
        'event': 'pusher:subscribe',
        'data': {
          'channel': channel,
        }
      };
      _sendPayload(payload);
    }
  }
}
