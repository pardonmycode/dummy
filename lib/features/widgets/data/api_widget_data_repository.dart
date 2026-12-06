import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:widgetly/core/services/auth_client.dart';
import 'package:widgetly/features/widgets/data/api_errors.dart';
import 'package:widgetly/features/widgets/core/widget_data_repository.dart';
import 'package:widgetly/features/widgets/core/widget_type_ids.dart';

const _timeout = Duration(seconds: 10);

/// Widget types whose entries the backend stores, mapped to its tracker names.
const _trackerTypes = {
  WidgetTypeIds.proteinTracker: Nutrients.protein,
  WidgetTypeIds.carbsTracker: Nutrients.carbs,
  WidgetTypeIds.fatTracker: Nutrients.fat,
  WidgetTypeIds.caloriesTracker: Nutrients.calories,
  WidgetTypeIds.fiberTracker: Nutrients.fiber,
  WidgetTypeIds.sugarTracker: Nutrients.sugar,
  WidgetTypeIds.caffeineTracker: Nutrients.caffeine,
  WidgetTypeIds.waterTracker: Nutrients.water,
};

/// API-backed implementation of WidgetDataRepository.
/// The client adds the Authorization header; its owner closes it.
class ApiWidgetDataRepository implements WidgetDataRepository {
  final String baseUrl;
  final AuthClient _client;

  ApiWidgetDataRepository({required this.baseUrl, required this._client});

  /// Returns the whole response (`schemaVersion`, `data`, `sources`, …),
  /// which is the format WidgetData.fromJson expects.
  @override
  Future<Map<String, dynamic>> getData(
    String widgetType,
    Map<String, dynamic> config,
  ) async {
    final location = config['location'];
    final url = Uri.parse('$baseUrl/widgets/$widgetType/data').replace(
      queryParameters: location is String && location.trim().isNotEmpty
          ? {'location': location.trim()}
          : null,
    );
    final response = await _send(widgetType, () => _client.get(url));

    final Object? body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (e) {
      throw ApiParseError(widgetType: widgetType, cause: e);
    }
    if (body is! Map<String, dynamic> || body['data'] is! Map) {
      throw ApiParseError(
        widgetType: widgetType,
        cause: 'expected an object with a "data" object',
      );
    }
    // "invalid" has empty data: like an error, it must not replace the
    // cached data of the tile (R2-L4). "stale" is the last valid data.
    if (body['status'] == 'error' || body['status'] == 'invalid') {
      throw Exception('Backend could not load $widgetType: ${body['data']}');
    }
    return body;
  }

  @override
  Future<Map<String, dynamic>> refresh(
    String widgetType,
    Map<String, dynamic> config,
  ) async {
    return getData(widgetType, config);
  }

  @override
  bool supportsEntries(String widgetType) =>
      _trackerTypes.containsKey(widgetType);

  /// [entry] needs `value` and `unit`; `note` and `timestamp` are optional.
  /// The backend stores entries per user, not per widget instance.
  @override
  Future<void> addEntry(
    String widgetType,
    String instanceId,
    Map<String, dynamic> entry,
  ) async {
    final tracker = _trackerTypes[widgetType];
    if (tracker == null) {
      throw ArgumentError.value(widgetType, 'widgetType', 'has no entries');
    }
    await _send(
      widgetType,
      () => _client.post(
        Uri.parse('$baseUrl/tracker/$tracker/entries'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(entry),
      ),
    );
  }

  Future<http.Response> _send(
    String widgetType,
    Future<http.Response> Function() request,
  ) async {
    final http.Response response;
    try {
      response = await request().timeout(_timeout);
    } on TimeoutException {
      throw ApiTimeout(timeout: _timeout, widgetType: widgetType);
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw ApiHttpError(
        statusCode: response.statusCode,
        widgetType: widgetType,
        body: response.body,
      );
    }
    return response;
  }
}
