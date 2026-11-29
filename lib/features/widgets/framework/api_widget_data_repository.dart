import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:widgetly/features/widgets/framework/widget_data_repository.dart';

/// API-backed implementation of WidgetDataRepository.
/// Requires the backend API to be available at the given base URL.
class ApiWidgetDataRepository implements WidgetDataRepository {
  final String baseUrl;
  final http.Client _client;

  ApiWidgetDataRepository({
    required this.baseUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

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
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        // API returns {data: {...}} wrapper
        if (body is Map && body.containsKey('data')) {
          return Map<String, dynamic>.from(body['data'] as Map);
        }
        return body is Map ? Map<String, dynamic>.from(body) : {};
      }
      throw Exception('API returned ${response.statusCode} for $widgetType');
    } on FormatException catch (e) {
      throw Exception('Invalid JSON from API for $widgetType: $e');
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
  void addEntry(String widgetType, String instanceId, Map<String, dynamic> entry) {
    // API backend doesn't support synchronous addEntry
    // In a real implementation, this would POST to the API
  }

  void dispose() {
    _client.close();
  }
}
