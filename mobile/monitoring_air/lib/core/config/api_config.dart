import 'dart:io';

class ApiConfig {
  static const int port = 3000;

  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:$port';
    }

    return 'http://localhost:$port';
  }
}