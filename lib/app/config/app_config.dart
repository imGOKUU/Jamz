import 'package:flutter/foundation.dart';

/// Build-time configuration.
///
/// Override the API host per build:
///   flutter run --dart-define=API_BASE_URL=https://api.example.com
class AppConfig {
  AppConfig._();

  static const String _baseUrlOverride = String.fromEnvironment('API_BASE_URL');

  /// Defaults to the local dev server. The Android emulator reaches the host
  /// machine's localhost via 10.0.2.2. On a physical phone, pass your
  /// computer's LAN IP with --dart-define instead.
  static String get apiBaseUrl {
    if (_baseUrlOverride.isNotEmpty) return _baseUrlOverride;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// Logs every request/response in debug builds.
  static const bool logNetwork = kDebugMode;
}
