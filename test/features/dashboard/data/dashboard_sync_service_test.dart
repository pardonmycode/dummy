import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:widgetly/features/dashboard/data/dashboard_sync_service.dart';
import 'package:widgetly/core/models/result.dart';

void main() {
  group('Dashboard sync service', () {
    late DashboardSyncService syncService;

    setUp(() {
      syncService = DashboardSyncService(
        baseUrl: 'http://example.com/api',
        client: http.Client(),
      );
    });

    test('exportLayout produces valid versioned JSON', () {
      final dashboard = {
        'id': 'test-dash',
        'name': 'Test Dashboard',
        'widgets': [
          {'id': 'a', 'widgetType': 'weather_summary'},
          {'id': 'b', 'widgetType': 'steps_tracker'},
        ],
      };

      final json = syncService.exportLayout(dashboard);

      // Should be valid JSON
      expect(json, isNotEmpty);
      // Should contain version
      expect(json, contains('"version":2'));
      // Should contain dashboard name
      expect(json, contains('Test Dashboard'));
    });

    test('importLayout handles versioned format', () {
      const json = '''
      {
        "version": 2,
        "exportedAt": "2026-11-27T10:00:00Z",
        "dashboard": {
          "id": "imported-dash",
          "name": "Imported Dashboard",
          "widgets": []
        }
      }
      ''';

      final result = syncService.importLayout(json);

      expect(result, isA<Ok>());
      expect((result as Ok).value['name'], 'Imported Dashboard');
      expect((result as Ok).value['id'], 'imported-dash');
    });

    test('importLayout handles legacy format', () {
      const json = '''
      {
        "id": "legacy-dash",
        "name": "Legacy Dashboard",
        "widgets": []
      }
      ''';

      final result = syncService.importLayout(json);

      expect(result, isA<Ok>());
      expect((result as Ok).value['name'], 'Legacy Dashboard');
    });

    test('importLayout rejects invalid JSON', () {
      final result = syncService.importLayout('not valid json');

      expect(result, isA<Err>());
    });

    test('importLayout rejects non-object JSON', () {
      final result = syncService.importLayout('"just a string"');

      expect(result, isA<Err>());
    });
  });
}
