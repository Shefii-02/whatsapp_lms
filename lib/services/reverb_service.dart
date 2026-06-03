import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReverbService {
  WebSocketChannel? _channel;
  StreamSubscription? _sub;

  bool _connected = false;
  bool get connected => _connected;

  String? _socketId;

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
    final channel = "private-conversation.$conversationId";

    _send({
      "event": "pusher:subscribe",
      "data": {
        "channel": channel,
      }
    });

    print("📡 subscribed: $channel");
  }

  // ─────────────────────────────────────────────
  // UNSUBSCRIBE
  // ─────────────────────────────────────────────
  Future<void> unsubscribeConversation(int conversationId) async {
    final channel = "private-conversation.$conversationId";

    _send({
      "event": "pusher:unsubscribe",
      "data": {
        "channel": channel,
      }
    });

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

      final event = data['event'];
      final payload = data['data'];

      print("📩 WS EVENT: $event");

      switch (event) {
        case "pusher:connection_established":
          _socketId = jsonDecode(payload)['socket_id'];
          print("✅ Socket ID: $_socketId");
          break;

        case "MessageSent":
        // handle later via callback integration
          break;

        case "MessageUpdated":
          break;

        case "MessageDeleted":
          break;

        case "UserTyping":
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
  }
}