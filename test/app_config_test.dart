import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/core/services/http_client.dart';
import 'package:widgetly/features/auth/ui/login_page.dart';
import 'package:widgetly/features/dashboard/data/dashboard_sync_service.dart';
import 'package:widgetly/features/dashboard/ui/dashboard_view.dart';
import 'package:widgetly/features/widgets/data/widget_data_repository_provider.dart';
import 'package:widgetly/main.dart';

import 'test_helpers.dart';

void main() {
  setUp(() async {
    await setupTestEnvironment();
    FlutterSecureStorage.setMockInitialValues({});
  });
  tearDown(teardownTestEnvironment);

  for (final useApi in [true, false]) {
    testWidgets('useApi: $useApi decides whether a login is needed',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appConfigProvider.overrideWithValue(
              AppConfig(useApi: useApi, apiBaseUrl: 'http://example.com/api'),
            ),
          ],
          child: const WidgetlyApp(),
        ),
      );
      // Long enough for the redirect and the delayed sample data
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(seconds: 1));
      }

      expect(find.byType(LoginPage), useApi ? findsOneWidget : findsNothing);
      expect(
        find.byType(DashboardView),
        useApi ? findsNothing : findsOneWidget,
      );
    });
  }

  test('login, widget data and sync share one URL and one client', () async {
    final urls = <String>[];
    final container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(useApi: true, apiBaseUrl: 'http://test.example/api'),
        ),
        httpClientProvider.overrideWithValue(
          MockClient((request) async {
            urls.add('${request.url}');
            return http.Response(
              '{"access_token": "abc", "data": {}, "dashboards": []}',
              200,
            );
          }),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(authServiceProvider)
        .login(email: 'a@example.com', password: 'secret');
    await container.read(widgetDataRepositoryProvider).getData('tasks', {});
    await container.read(dashboardSyncServiceProvider).syncFromServer();

    expect(urls, [
      'http://test.example/api/auth/login',
      'http://test.example/api/widgets/tasks/data',
      'http://test.example/api/dashboard/sync',
    ]);
  });
}
