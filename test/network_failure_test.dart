import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:fake_async/fake_async.dart';
import 'dart:async';

import 'package:widgetly/features/widgets/framework/api_widget_data_repository.dart';
import 'package:widgetly/features/widgets/framework/api_errors.dart';

void main() {
  group('Network failure handling', () {
    test('handles timeout correctly', () {
      fakeAsync((async) {
        final mockClient = MockClient((request) async {
          // Simulate slow response
          await Future.delayed(const Duration(seconds: 15));
          return http.Response('{"data": {}}', 200);
        });

        final repo = ApiWidgetDataRepository(
          baseUrl: 'http://localhost:8000/api',
          client: mockClient,
        );

        expect(
          () => repo.getData('weather', {}),
          throwsA(isA<ApiTimeout>()),
        );

        // Advance time past the 10s timeout
        async.elapse(const Duration(seconds: 11));
      });
    });

    test('handles 500 error correctly', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      final repo = ApiWidgetDataRepository(
        baseUrl: 'http://localhost:8000/api',
        client: mockClient,
      );

      expect(
        () => repo.getData('weather', {}),
        throwsA(isA<Exception>()),
      );
    });

    test('handles invalid JSON correctly', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Not valid JSON', 200);
      });

      final repo = ApiWidgetDataRepository(
        baseUrl: 'http://localhost:8000/api',
        client: mockClient,
      );

      expect(
        () => repo.getData('weather', {}),
        throwsA(isA<Exception>()),
      );
    });

    test('handles network socket error', () async {
      final mockClient = MockClient((request) async {
        throw http.ClientException('Connection refused', request.url);
      });

      final repo = ApiWidgetDataRepository(
        baseUrl: 'http://localhost:8000/api',
        client: mockClient,
      );

      expect(
        () => repo.getData('weather', {}),
        throwsA(isA<Exception>()),
      );
    });
  });
}