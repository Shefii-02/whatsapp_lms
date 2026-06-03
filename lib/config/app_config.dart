class AppConfig {
  AppConfig._();


  static const String laravelUrl = 'https://univexa.in';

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
