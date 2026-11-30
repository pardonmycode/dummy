import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/features/widgets/framework/widget_providers.dart'
    show widgetLocalCacheProvider;

/// Secure storage key for the access token.
const _storage = FlutterSecureStorage();
const _tokenKey = 'widgetly_access_token';
const _timeout = Duration(seconds: 15);

/// Thrown when the backend rejects a login or registration.
class AuthException implements Exception {
  final int statusCode;

  const AuthException(this.statusCode);

  @override
  String toString() => 'AuthException: HTTP $statusCode';
}

/// Manages the access token, which is kept in secure storage so the user
/// stays logged in across app restarts.
///
/// Notifies listeners (the router) after every login and logout.
class AuthService extends ChangeNotifier {
  AuthService({this.onLogout});

  /// Runs on logout, before listeners are notified.
  final Future<void> Function()? onLogout;

  /// Whether a token is stored. An invalid or expired token is removed by
  /// AuthClient as soon as the backend rejects it.
  Future<bool> isAuthenticated() async => await getToken() != null;

  /// Get the stored access token, or null if not logged in.
  Future<String?> getToken() => _storage.read(key: _tokenKey);

  /// Log in and store the returned token.
  Future<void> login({required String email, required String password}) async {
    final response = await _post('login', {
      'email': email,
      'password': password,
    });
    final token = (jsonDecode(response.body) as Map)['access_token'] as String;
    await _storage.write(key: _tokenKey, value: token);
    notifyListeners();
  }

  /// Register a new user. Does not log in.
  Future<void> register({
    required String email,
    required String password,
    required String name,
  }) async {
    await _post('register', {
      'email': email,
      'password': password,
      'name': name,
    });
  }

  /// Delete the stored token and this user's cached data.
  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    await onLogout?.call();
    notifyListeners();
  }

  Future<http.Response> _post(String path, Map<String, String> body) async {
    final response = await http
        .post(
          Uri.parse('${AppConfig.apiBaseUrl}/auth/$path'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(_timeout);
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw AuthException(response.statusCode);
    }
    return response;
  }
}

/// Provider for the AuthService singleton.
final authServiceProvider = Provider<AuthService>((ref) {
  final cache = ref.watch(widgetLocalCacheProvider);
  final service = AuthService(onLogout: cache.clearAll);
  ref.onDispose(service.dispose);
  return service;
});
