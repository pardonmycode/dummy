import 'package:flutter/foundation.dart';

/// Use the real backend instead of sample data:
/// `--dart-define=USE_API=true` (`1` works too).
const bool kUseApi = bool.fromEnvironment('USE_API') ||
    String.fromEnvironment('USE_API') == '1';

/// Optional: `--dart-define=API_BASE_URL=http://10.0.2.2:8000/api`
const String _apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

enum Environment { dev, staging, prod }

class AppConfig {
  static const Environment environment = kReleaseMode
      ? Environment.prod
      : Environment.dev;

  /// Backend URL including `/api`, without a trailing slash.
  static String get apiBaseUrl {
    if (_apiBaseUrlOverride.isNotEmpty) {
      return _apiBaseUrlOverride.replaceFirst(RegExp(r'/+$'), '');
    }
    switch (environment) {
      case Environment.dev:
        return 'http://localhost:8000/api';
      case Environment.staging:
        return 'https://staging-api.widgetly.app/api';
      case Environment.prod:
        return 'https://api.widgetly.app/api';
    }
  }

  static String get supabaseUrl {
    switch (environment) {
      case Environment.dev:
        return 'https://dev.supabase.co';
      case Environment.staging:
        return 'https://staging.supabase.co';
      case Environment.prod:
        return 'https://prod.supabase.co';
    }
  }

  // API keys should be configured via the backend or environment variables.
  // Hardcoding keys in client code is insecure.
  // - supabaseAnonKey: Configure via supabase config or env var
  // - mapboxToken: Configure via mapbox config or env var
  // - openaiApiKey: Should be on backend, not in client binary

  static bool get isDebug => kDebugMode;
  static bool get isRelease => kReleaseMode;
}
