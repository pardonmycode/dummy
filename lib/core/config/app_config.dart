import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The app's settings. Read them through [appConfigProvider], so that tests
/// can override them.
class AppConfig {
  const AppConfig({required this.useApi, required this.apiBaseUrl});

  /// Reads the build settings:
  /// - `--dart-define=USE_API=true` (`1` works too): real backend instead of
  ///   sample data
  /// - `--dart-define=API_BASE_URL=http://10.0.2.2:8000/api`: another backend
  factory AppConfig.fromEnvironment() {
    const url = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: kReleaseMode
          ? 'https://api.widgetly.app/api'
          : 'http://localhost:8000/api',
    );
    return AppConfig(
      useApi: const bool.fromEnvironment('USE_API') ||
          const String.fromEnvironment('USE_API') == '1',
      apiBaseUrl: url.replaceFirst(RegExp(r'/+$'), ''),
    );
  }

  final bool useApi;

  /// Backend URL including `/api`, without a trailing slash.
  final String apiBaseUrl;
}

final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);
