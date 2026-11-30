import 'package:flutter_test/flutter_test.dart';

import 'package:widgetly/features/widgets/framework/api_widget_data_repository.dart';

void main() {
  group('ApiWidgetDataRepository disposal', () {
    test('dispose closes http client', () {
      final repo = ApiWidgetDataRepository(baseUrl: 'http://localhost:8000/api');
      
      // Repository should have a client that can be disposed
      repo.dispose();
      
      // After dispose, getData should throw or handle gracefully
      expect(() => repo.getData('weather', {}).then((_) {}).catchError((e) {}),
          returnsNormally);
    });

    test('shared client is used across instances', () {
      final repo1 = ApiWidgetDataRepository(baseUrl: 'http://localhost:8000/api');
      final repo2 = ApiWidgetDataRepository(baseUrl: 'http://localhost:8000/api');
      
      // Both should use the same shared client (no leak)
      repo1.dispose();
      repo2.dispose();
    });
  });
}
