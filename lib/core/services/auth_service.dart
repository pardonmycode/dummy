import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

import 'package:widgetly/core/config/app_config.dart';

/// Service for authentication with the backend API.
class AuthService {
  static final _baseUrl = AppConfig.apiBaseUrl;
  
  // Token storage
  String? _accessToken;
  String? _refreshToken;
  
  /// Check if user is authenticated.
  bool get isAuthenticated => _accessToken != null;
  
  /// Get current access token.
  String? get accessToken => _accessToken;
  
  /// Set tokens after login.
  void setTokens(String access, String? refresh) {
    _accessToken = access;
    _refreshToken = refresh;
  }
  
  /// Refresh the access token using the refresh token.
  Future<String> refreshToken() async {
    if (_refreshToken == null) {
      throw Exception('No refresh token available');
    }
    
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh_token': _refreshToken}),
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _accessToken = data['access_token'];
        if (data['refresh_token'] != null) {
          _refreshToken = data['refresh_token'];
        }
        return _accessToken!;
      }
      
      throw Exception('Token refresh failed: ${response.body}');
    } on TimeoutException {
      throw Exception('Token refresh timed out');
    } on http.ClientException catch (e) {
      throw Exception('Network error during token refresh: $e');
    } catch (e) {
      throw Exception('Failed to refresh token: $e');
    }
  }
  
  /// Logout and clear tokens.
  void logout() {
    _accessToken = null;
    _refreshToken = null;
  }

  /// Register a new user.
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'name': name,
      }),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }

    throw Exception('Registration failed: ${response.body}');
  }

  /// Login an existing user.
  Future<String> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['access_token'];
      final refresh = data['refresh_token'];
      setTokens(token, refresh);
      return token;
    }

    throw Exception('Login failed: ${response.body}');
  }
}