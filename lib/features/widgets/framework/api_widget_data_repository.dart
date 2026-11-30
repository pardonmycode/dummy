import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:widgetly/features/widgets/framework/widget_data_repository.dart';
import 'package:widgetly/features/widgets/framework/api_errors.dart';
import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/core/services/auth_client.dart';

/// API-backed implementation of WidgetDataRepository.
/// Uses an AuthClient that automatically adds the Authorization header.
class ApiWidgetDataRepository implements WidgetDataRepository {
  final String baseUrl;
  final AuthService _authService;
  late final AuthClient _client;

  ApiWidgetDataRepository({
    required this.baseUrl,
    required AuthService authService,
    AuthClient? client,
  }) : _authService = authService {
    _client = client ?? AuthClient(_authService);
  }

  @override
  Future<Map<String, dynamic>> getData(
    String widgetType,
    Map<String, dynamic> config,
  ) async {
    final url = Uri.parse('$baseUrl/widgets/$widgetType/data');
    try {
      final response = await _client.get(
        url,
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        // API returns {data: {...}} wrapper
        if (body is Map && body.containsKey('data')) {
          return Map<String, dynamic>.from(body['data'] as Map);
        }
        return body is Map ? Map<String, dynamic>.from(body) : {};
      }

      throw ApiHttpError(
        statusCode: response.statusCode,
        widgetType: widgetType,
        body: response.body,
      );
    } on TimeoutException catch (e) {
      throw ApiTimeout(
        timeout: const Duration(seconds: 10),
        widgetType: widgetType,
      );
    } on ApiHttpError {
      rethrow;
    } on ApiTimeout {
      rethrow;
    } on ApiParseError {
      rethrow;
    } catch (e) {
      throw Exception('Failed to fetch $widgetType data: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> refresh(
    String widgetType,
    Map<String, dynamic> config,
  ) async {
    return getData(widgetType, config);
  }

  @override
  void addEntry(
    String widgetType,
    String instanceId,
    Map<String, dynamic> entry,
  ) {
    // Fire and forget — API call happens in background
    unawaited(_addEntryImpl(widgetType, instanceId, entry));
  }

  Future<void> _addEntryImpl(
    String widgetType,
    String instanceId,
    Map<String, dynamic> entry,
  ) async {
    final url = Uri.parse('$baseUrl/tracker/$widgetType/entries');
    try {
      final response = await _client.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'widget_id': instanceId,
          'entry': entry,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200 && response.statusCode != 201) {
        debugPrint('[API] Failed to add entry ($response.statusCode): ${response.body}');
      }
    } catch (e) {
      debugPrint('[API] Failed to add entry for $widgetType: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}