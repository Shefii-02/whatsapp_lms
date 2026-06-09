class AppConfig {
  AppConfig._();

// In lib/config/app_config.dart — add this line:
  static const String supportWhatsApp = String.fromEnvironment(
    'SUPPORT_WHATSAPP',
    defaultValue: '+919999999999', // replace with real number
  );
  static const String laravelUrl = 'https://univexa.in';
  static const String appName = 'Nexus App';
  static const String reverbHost = '31.97.226.62';
  static const int reverbPort = 8080;
  static const bool reverbTLS = false;
  // Reverb
  static const String reverbKey = 'mskhf739shfnc9274kfnd936';
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static String get reverbWsUrl {
    return 'wss://$reverbHost/app/$reverbKey'
        '?protocol=7&client=js&version=8.4.0&flash=false';
  }
}
