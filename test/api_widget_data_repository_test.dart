import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:widgetly/core/services/auth_client.dart';
import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/features/widgets/framework/api_errors.dart';
import 'package:widgetly/features/widgets/framework/api_widget_data_repository.dart';
import 'package:widgetly/features/widgets/framework/widget_data.dart';
import 'package:widgetly/features/widgets/framework/widget_type_ids.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  ApiWidgetDataRepository repository(
    Future<http.Response> Function(http.Request) handler,
  ) =>
      ApiWidgetDataRepository(
        baseUrl: 'http://example.com/api',
        client: AuthClient(AuthService(), inner: MockClient(handler)),
      );

  test('keeps the envelope and sends the location', () async {
    late Uri url;
    final repo = repository((request) async {
      url = request.url;
      return http.Response.bytes(
        utf8.encode(jsonEncode({
          'schemaVersion': 2,
          'data': {'condition': 'Bewölkt'},
          'sources': [
            {'name': 'Open-Meteo'},
          ],
          'generatedAt': '2026-01-01T00:00:00+00:00',
          'status': 'ok',
        })),
        200,
      );
    });

    final json = await repo.getData(
      WidgetTypeIds.weather,
      {'location': 'Köln'},
    );

    expect(url.path, '/api/widgets/weather/data');
    expect(url.queryParameters, {'location': 'Köln'});
    final data = WidgetData.fromJson(json);
    expect(data.data, {'condition': 'Bewölkt'});
    expect(data.sources.single['name'], 'Open-Meteo');
  });

  test('rejects text instead of a data object', () {
    final repo = repository(
      (_) async => http.Response('{"data": "Mock AI response"}', 200),
    );
    expect(
      repo.getData(WidgetTypeIds.weather, {}),
      throwsA(isA<ApiParseError>()),
    );
  });

  test('addEntry uses the tracker name and the backend format', () async {
    late http.Request sent;
    final repo = repository((request) async {
      sent = request;
      return http.Response('{}', 200);
    });

    await repo.addEntry(
      WidgetTypeIds.proteinTracker,
      'some-id',
      {'value': 20, 'unit': 'g'},
    );

    expect(sent.url.path, '/api/tracker/protein/entries');
    expect(jsonDecode(sent.body), {'value': 20, 'unit': 'g'});
  });

  test('addEntry reports a failed request', () {
    final repo = repository((_) async => http.Response('', 500));
    expect(
      repo.addEntry(
        WidgetTypeIds.proteinTracker,
        'some-id',
        {'value': 20, 'unit': 'g'},
      ),
      throwsA(isA<ApiHttpError>()),
    );
    expect(repo.supportsEntries(WidgetTypeIds.weather), isFalse);
  });
}
