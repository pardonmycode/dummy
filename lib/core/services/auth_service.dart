import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:widgetly/core/config/app_config.dart';

/// Service for authentication with the backend API.
class AuthService {
  static final _baseUrl = AppConfig.apiBaseUrl;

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
      return data['access_token'];
    }

    throw Exception('Login failed: ${response.body}');
  }
}