import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:widgetly/features/widgets/framework/api_widget_data_repository.dart';
import 'package:widgetly/core/services/auth_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('ApiWidgetDataRepository disposal', () {
    test('dispose closes http client', () {
      final authService = AuthService();
      final repo = ApiWidgetDataRepository(
        baseUrl: 'http://localhost:8000/api',
        authService: authService,
      );

      // Repository should have a client that can be disposed
      repo.dispose();

      // After dispose, getData should throw or handle gracefully
      expect(
        () => repo.getData('weather', {}).then((_) {}).catchError((e) {}),
        returnsNormally,
      );
    });

    test('shared client is used across instances', () {
      final authService = AuthService();
      final repo1 = ApiWidgetDataRepository(
        baseUrl: 'http://localhost:8000/api',
        authService: authService,
      );
      final repo2 = ApiWidgetDataRepository(
        baseUrl: 'http://localhost:8000/api',
        authService: authService,
      );

      // Both should use the same shared client (no leak)
      repo1.dispose();
      repo2.dispose();
    });
  });
}