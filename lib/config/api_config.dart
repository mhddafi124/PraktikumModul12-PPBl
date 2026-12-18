import 'package:flutter/foundation.dart';

class ApiConfig {
  // Chrome: localhost; Android emulator: 10.0.2.2.
  // Override dengan --dart-define=API_BASE_URL=http://IP:8000/api
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl => _override.isNotEmpty
      ? _override.replaceFirst(RegExp(r'/+$'), '')
      : kIsWeb
          ? 'http://127.0.0.1:8000/api'
          : defaultTargetPlatform == TargetPlatform.android
              ? 'http://10.0.2.2:8000/api'
              : 'http://127.0.0.1:8000/api';
}
