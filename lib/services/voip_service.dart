import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VoipService {
  static const _channel = MethodChannel('voip_channel');

  static Future<void> init(Function(String token) onToken) async {
    final prefs = await SharedPreferences.getInstance();

    // 🔁 Load existing token first
    final savedToken = prefs.getString('voip_token');
    if (savedToken != null) {
      print("📦 Existing VoIP Token: $savedToken");
      onToken(savedToken); // send again if needed
    }

    _channel.setMethodCallHandler((call) async {
      if (call.method == 'voipToken') {
        final token = call.arguments as String;

        print("📞 New VoIP Token: $token");

        // 💾 SAVE TOKEN
        await prefs.setString('voip_token', token);

        onToken(token);
      }
    });
  }
}