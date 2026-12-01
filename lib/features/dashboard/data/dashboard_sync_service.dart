import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/core/models/result.dart';
import 'package:widgetly/core/services/auth_client.dart';

/// Service for syncing dashboard layouts with the backend.
/// Uses Result pattern for proper error handling.
class DashboardSyncService {
  static const _timeout = Duration(seconds: 15);
  static const _headers = {'Content-Type': 'application/json'};

  final String _baseUrl;
  final http.Client _client;

  /// Server requests need a client that sends the token (AuthClient).
  DashboardSyncService({required this._baseUrl, required this._client});

  /// Upload all local dashboards to the backend.
  Future<Result<bool, String>> syncToServer(
    List<Map<String, dynamic>> dashboards,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse('$_baseUrl/dashboard/sync'),
        headers: _headers,
        body: jsonEncode({'dashboards': dashboards}),
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        return const Ok(true);
      }
      return Err('Server returned ${response.statusCode}');
    } on TimeoutException {
      return const Err('Request timed out');
    } on http.ClientException {
      return const Err('No network connection');
    } catch (e) {
      return Err('Sync failed: $e');
    }
  }

  /// Download all synced dashboards from the backend.
  Future<Result<List<Map<String, dynamic>>, String>> syncFromServer() async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl/dashboard/sync'),
        headers: _headers,
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final dashboards = List<Map<String, dynamic>>.from(
          data['dashboards'] ?? [],
        );
        return Ok(dashboards);
      }
      return Err('Server returned ${response.statusCode}');
    } on TimeoutException {
      return const Err('Request timed out');
    } on http.ClientException {
      return const Err('No network connection');
    } catch (e) {
      return Err('Sync failed: $e');
    }
  }

  /// Get all available dashboard templates.
  Future<Result<List<Map<String, dynamic>>, String>> getTemplates() async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl/dashboard/templates'),
        headers: _headers,
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final templates = List<Map<String, dynamic>>.from(
          data['templates'] ?? [],
        );
        return Ok(templates);
      }
      return Err('Server returned ${response.statusCode}');
    } on TimeoutException {
      return const Err('Request timed out');
    } on http.ClientException {
      return const Err('No network connection');
    } catch (e) {
      return Err('Templates failed: $e');
    }
  }

  /// Apply a template to a dashboard.
  Future<Result<bool, String>> applyTemplate(
    String templateId,
    int dashboardId,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse('$_baseUrl/dashboard/templates/$templateId/apply'),
        headers: _headers,
        body: jsonEncode({'dashboard_id': dashboardId}),
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        return const Ok(true);
      }
      return Err('Server returned ${response.statusCode}');
    } on TimeoutException {
      return const Err('Request timed out');
    } on http.ClientException {
      return const Err('No network connection');
    } catch (e) {
      return Err('Template apply failed: $e');
    }
  }

  /// Export current layout as JSON string with schema versioning.
  String exportLayout(Map<String, dynamic> dashboard) {
    final export = {
      'version': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'dashboard': dashboard,
    };
    return jsonEncode(export);
  }

  /// Import a layout from JSON string with validation.
  Result<Map<String, dynamic>, String> importLayout(String json) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map) {
        return const Err('Invalid JSON format: not an object');
      }

      // Handle both versioned and legacy formats
      if (decoded['version'] != null) {
        // Versioned format
        final dashboard = decoded['dashboard'];
        if (dashboard is! Map) {
          return const Err('Invalid layout: missing dashboard object');
        }
        return Ok(Map<String, dynamic>.from(dashboard));
      } else {
        // Legacy format (backward compatible)
        return Ok(Map<String, dynamic>.from(decoded));
      }
    } on FormatException {
      return const Err('Invalid JSON format');
    } catch (e) {
      return Err('Import failed: $e');
    }
  }
}

/// Sync service that sends the user's token.
final dashboardSyncServiceProvider = Provider<DashboardSyncService>(
  (ref) => DashboardSyncService(
    baseUrl: ref.watch(appConfigProvider).apiBaseUrl,
    client: ref.watch(authClientProvider),
  ),
);
