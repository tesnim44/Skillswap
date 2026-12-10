import 'package:flutter/foundation.dart';

class AppConfig {
  /// Override this at build time with --dart-define=API_BASE_URL=<url>.
  /// Chrome and iOS can reach the local API through localhost; the Android
  /// emulator uses its host-machine alias instead.
  static String get apiBaseUrl {
    const configuredUrl = String.fromEnvironment('API_BASE_URL');
    if (configuredUrl.isNotEmpty) return configuredUrl;

    if (kIsWeb || defaultTargetPlatform == TargetPlatform.iOS) {
      return 'http://localhost:5000/api';
    }
    return 'http://10.0.2.2:5000/api';
  }

  static String get socketUrl => apiBaseUrl.endsWith('/api')
      ? apiBaseUrl.substring(0, apiBaseUrl.length - 4)
      : apiBaseUrl;
}
