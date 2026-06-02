class ApiConfig {
  ApiConfig._();

  // Change these endpoints to connect to your Laravel server
  static const String apiBaseUrl = 'http://127.0.0.1:8000';
  static const String reverbHost = '127.0.0.1';
  static const int reverbPort = 8080;
  static const String reverbAppKey = 'reverb_app_key'; // Replace with your Laravel REVERB_APP_KEY
  static const String reverbScheme = 'ws'; // Use 'wss' for production HTTPS/WSS
  
  // Build WebSocket URL for Reverb (Pusher protocol compliant)
  static String get reverbWsUrl {
    return '$reverbScheme://$reverbHost:$reverbPort/app/$reverbAppKey?protocol=7&client=js&version=8.4.0-rc2&flash=false';
  }

  // Request timeouts
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
