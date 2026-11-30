import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetly/core/config/app_config.dart';

/// Secure storage key for the access token.
const _storage = FlutterSecureStorage();
const _tokenKey = 'widgetly_access_token';

/// AuthService manages authentication state with persistent token storage.
/// The token is persisted in FlutterSecureStorage so the user stays logged in
/// across app restarts.
class AuthService {
  AuthService();

  /// Check if user is authenticated (has a stored token).
  Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null;
  }

  /// Get the stored access token, or null if not logged in.
  Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  /// Login with email and password, storing the returned token.
  Future<String> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${AppConfig.apiBaseUrl}/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Login failed (${response.statusCode}): ${response.body}');
    }

    final data = jsonDecode(response.body);
    final token = data['access_token'];
    if (token == null) {
      throw Exception('Login response missing access_token');
    }

    // Store token persistently
    await _storage.write(key: _tokenKey, value: token);
    return token;
  }

  /// Register a new user.
  Future<void> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final response = await http.post(
      Uri.parse('${AppConfig.apiBaseUrl}/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'name': name,
      }),
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Registration failed (${response.statusCode}): ${response.body}');
    }
  }

  /// Logout: clear the stored token.
  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
  }
}

/// Provider for the AuthService singleton.
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});