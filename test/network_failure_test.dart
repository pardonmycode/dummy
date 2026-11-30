import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:widgetly/features/widgets/framework/api_widget_data_repository.dart';
import 'package:widgetly/features/widgets/framework/api_errors.dart';
import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/core/services/auth_client.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('Network failure handling', () {
    test('handles timeout correctly', () async {
      final mockHttp = MockClient((request) async {
        // Simulate timeout by waiting longer than the timeout duration
        await Future.delayed(const Duration(seconds: 11));
        return http.Response('{"data": {}}', 200);
      });

      final authService = AuthService();
      final authClient = AuthClient(authService, inner: mockHttp);
      final repo = ApiWidgetDataRepository(
        baseUrl: 'http://localhost:8000/api',
        authService: authService,
        client: authClient,
      );

      // Expect ApiTimeout to be thrown after 10 seconds
      expect(
        () => repo.getData('weather', {}),
        throwsA(isA<ApiTimeout>()),
        timeout: const Timeout(seconds: 15),
      );
    });

    test('handles 500 error correctly', () async {
      final mockHttp = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      final authService = AuthService();
      final authClient = AuthClient(authService, inner: mockHttp);
      final repo = ApiWidgetDataRepository(
        baseUrl: 'http://localhost:8000/api',
        authService: authService,
        client: authClient,
      );

      expect(
        () => repo.getData('weather', {}),
        throwsA(isA<ApiHttpError>()),
      );
    });

    test('handles invalid JSON correctly', () async {
      final mockHttp = MockClient((request) async {
        return http.Response('Not valid JSON', 200);
      });

      final authService = AuthService();
      final authClient = AuthClient(authService, inner: mockHttp);
      final repo = ApiWidgetDataRepository(
        baseUrl: 'http://localhost:8000/api',
        authService: authService,
        client: authClient,
      );

      expect(
        () => repo.getData('weather', {}),
        throwsA(isA<Exception>()),
      );
    });

    test('handles network socket error', () async {
      final mockHttp = MockClient((request) async {
        throw http.ClientException('Connection refused', request.url);
      });

      final authService = AuthService();
      final authClient = AuthClient(authService, inner: mockHttp);
      final repo = ApiWidgetDataRepository(
        baseUrl: 'http://localhost:8000/api',
        authService: authService,
        client: authClient,
      );

      expect(
        () => repo.getData('weather', {}),
        throwsA(isA<Exception>()),
      );
    });
  });
}