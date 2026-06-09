import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Holds per-channel callbacks so multiple subscriptions don't overwrite each other
class _ChannelCallbacks {
  final Function(dynamic) onMessage;
  final Function(dynamic) onMessageUpdated;
  final Function(int) onMessageDeleted;
  final Function(int) onMessageRead;
  final Function(int, dynamic) onReactionAdded;
  final Function(int, bool) onTyping;

  const _ChannelCallbacks({
    required this.onMessage,
    required this.onMessageUpdated,
    required this.onMessageDeleted,
    required this.onMessageRead,
    required this.onReactionAdded,
    required this.onTyping,
  });
}

class ReverbService {
  WebSocketChannel? _channel;
  StreamSubscription? _sub;

  // FIX: was never assigned — caused null crash on every auth call
  String? _authEndpoint;

  bool _connected = false;
  bool get connected => _connected;

  String? _socketId;

  // FIX: store callbacks per channel so subscriptions don't overwrite each other
  final Map<String, _ChannelCallbacks> _channelCallbacks = {};

  // ─────────────────────────────────────────────
  // CONNECT
  // ─────────────────────────────────────────────
  Future<void> connect({
    required String host,
    required int port,
    required String appKey,
    required String authEndpoint,
    required bool useTLS,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null) {
      throw Exception("Missing auth token");
    }

    // FIX: assign _authEndpoint here — previously it was accepted as a param
    // but never stored, so _getAuthSignature always received null
    _authEndpoint = authEndpoint;

    final scheme = useTLS ? "wss" : "ws";
    final url = "$scheme://$host:$port/app/$appKey";

    _channel = WebSocketChannel.connect(Uri.parse(url));

    print("🚀 Reverb WS connecting: $url");

    _sub = _channel!.stream.listen(
          (event) {
        _handleEvent(event);
      },
      onError: (e) {
        _connected = false;
        print("❌ WS error: $e");
      },
      onDone: () {
        _connected = false;
        print("❌ WS closed");
      },
    );

    _connected = true;
  }

  Future<String> _getAuthSignature(
      String authEndpoint,
      String channelName,
      ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    final response = await Dio().post(
      authEndpoint,
      data: {
        'socket_id': _socketId,
        'channel_name': channelName,
      },
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ),
    );

    return response.data['auth'];
  }

  // ─────────────────────────────────────────────
  // SUBSCRIBE PRIVATE CHANNEL
  // ─────────────────────────────────────────────
  Future<void> subscribeConversation({
    required int conversationId,
    required Function(dynamic) onMessage,
    required Function(dynamic) onMessageUpdated,
    required Function(int) onMessageDeleted,
    required Function(int) onMessageRead,
    required Function(int, dynamic) onReactionAdded,
    required Function(int, bool) onTyping,
  }) async {
    // Guard: _authEndpoint must be set via connect() first
    if (_authEndpoint == null) {
      throw Exception(
        "ReverbService not connected. Call connect() before subscribing.",
      );
    }

    final channel = "private-conversation.$conversationId";

    // FIX: store callbacks keyed by channel name so multiple active
    // subscriptions each keep their own handlers
    _channelCallbacks[channel] = _ChannelCallbacks(
      onMessage: onMessage,
      onMessageUpdated: onMessageUpdated,
      onMessageDeleted: onMessageDeleted,
      onMessageRead: onMessageRead,
      onReactionAdded: onReactionAdded,
      onTyping: onTyping,
    );

    final auth = await _getAuthSignature(_authEndpoint!, channel);

    _send({
      "event": "pusher:subscribe",
      "data": {
        "channel": channel,
        "auth": auth,
      },
    });
  }

  // ─────────────────────────────────────────────
  // UNSUBSCRIBE
  // ─────────────────────────────────────────────
  Future<void> unsubscribeConversation(int conversationId) async {
    final channel = "private-conversation.$conversationId";

    _send({
      "event": "pusher:unsubscribe",
      "data": {"channel": channel},
    });

    // FIX: clean up stored callbacks when unsubscribing
    _channelCallbacks.remove(channel);

    print("❌ unsubscribed: $channel");
  }

  // ─────────────────────────────────────────────
  // SEND RAW FRAME
  // ─────────────────────────────────────────────
  void _send(Map data) {
    _channel?.sink.add(jsonEncode(data));
  }

  // ─────────────────────────────────────────────
  // HANDLE INCOMING EVENTS
  // ─────────────────────────────────────────────
  void _handleEvent(dynamic raw) {
    try {
      final data = jsonDecode(raw);

      final event = data['event'] as String?;
      final payload = data['data'];
      // FIX: read the channel field from the frame so we can look up
      // the correct callbacks for that subscription
      final channel = data['channel'] as String?;

      print("📩 WS EVENT: $event  channel: $channel");

      switch (event) {
        case "pusher:connection_established":
          _socketId = jsonDecode(payload)['socket_id'];
          print("✅ Socket ID: $_socketId");
          break;

        case "message.sent":
          final cb = channel != null ? _channelCallbacks[channel] : null;
          if (cb == null) break;
          final decoded = payload is String ? jsonDecode(payload) : payload;
          cb.onMessage(decoded['message']);
          break;

        case "message.updated":
          final cb = channel != null ? _channelCallbacks[channel] : null;
          if (cb == null) break;
          final decoded = payload is String ? jsonDecode(payload) : payload;
          cb.onMessageUpdated(decoded['message']);
          break;

        case "message.deleted":
          final cb = channel != null ? _channelCallbacks[channel] : null;
          if (cb == null) break;
          final decoded = payload is String ? jsonDecode(payload) : payload;
          cb.onMessageDeleted(decoded['message_id'] as int);
          break;

        case "reaction.added":
          final cb = channel != null ? _channelCallbacks[channel] : null;
          if (cb == null) break;
          final decoded = payload is String ? jsonDecode(payload) : payload;
          cb.onReactionAdded(
            decoded['message_id'] as int,
            decoded['reactions'],
          );
          break;

        case "user.typing":
          final cb = channel != null ? _channelCallbacks[channel] : null;
          if (cb == null) break;
          final decoded = payload is String ? jsonDecode(payload) : payload;
          cb.onTyping(
            decoded['user_id'] as int,
            decoded['typing'] as bool,
          );
          break;

        case "pusher:error":
          print("⚠️ Pusher error: $payload");
          break;

        default:
          print("ℹ️ Unknown event: $data");
      }
    } catch (e) {
      print("❌ Parse error: $e");
    }
  }

  // ─────────────────────────────────────────────
  // DISCONNECT
  // ─────────────────────────────────────────────
  void disconnect() {
    _sub?.cancel();
    _channel?.sink.close();
    _connected = false;
    // FIX: clear all stored callbacks on disconnect
    _channelCallbacks.clear();
  }
}