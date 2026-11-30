import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:widgetly/features/widgets/framework/widget_data_repository.dart';
import 'package:widgetly/features/widgets/framework/api_errors.dart';

/// API-backed implementation of WidgetDataRepository.
/// Uses a shared HTTP client to avoid connection pool exhaustion.
class ApiWidgetDataRepository implements WidgetDataRepository {
  final String baseUrl;
  late final http.Client _client;
  final bool _ownsClient;

  ApiWidgetDataRepository({
    required this.baseUrl,
    http.Client? client,
  })  : _ownsClient = client == null {
    if (client != null) {
      _client = client;
    } else {
      _client = _getSharedClient();
    }
  }

  static http.Client? _sharedClient;
  static bool _isSharedClientInitialized = false;

  static http.Client _getSharedClient() {
    if (!_isSharedClientInitialized) {
      _sharedClient = http.Client();
      _isSharedClientInitialized = true;
    }
    return _sharedClient!;
  }

  static void disposeSharedClient() {
    if (_isSharedClientInitialized) {
      _sharedClient?.close();
      _sharedClient = null;
      _isSharedClientInitialized = false;
    }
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
    } on FormatException catch (_) {
      throw ApiParseError(widgetType: widgetType, cause: e);
    } on ApiTimeout {
      rethrow;
    } on ApiHttpError {
      rethrow;
    } on TimeoutException catch (_) {
      throw ApiTimeout(timeout: const Duration(seconds: 10), widgetType: widgetType);
    } catch (_) {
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
  void addEntry(String widgetType, String instanceId, Map<String, dynamic> entry) {
    // API backend doesn't support synchronous addEntry
    // In a real implementation, this would POST to the API
  }

  void dispose() {
    // Only close if we own the client (not shared)
    if (_ownsClient) {
      _client.close();
    }
    // Shared client is disposed via ApiWidgetDataRepository.disposeSharedClient()
    // at app shutdown
  }
}
