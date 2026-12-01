import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:widgetly/features/widgets/framework/widget_data_repository.dart';
import 'package:widgetly/features/widgets/framework/mock_widget_data_provider.dart';
import 'package:widgetly/features/widgets/framework/api_widget_data_repository.dart';
import 'package:widgetly/core/services/auth_client.dart';
import 'package:widgetly/core/services/auth_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('WidgetDataRepository interface', () {
    test('MockWidgetDataProvider implements WidgetDataRepository', () {
      final repo = MockWidgetDataProvider(
      ProviderContainer().read(widgetRegistryProvider),
    );
      expect(repo, isA<WidgetDataRepository>());
    });

    test('ApiWidgetDataRepository implements WidgetDataRepository', () {
      final authService = AuthService();
      final repo = ApiWidgetDataRepository(
        baseUrl: 'http://example.com',
        client: AuthClient(authService),
      );
      expect(repo, isA<WidgetDataRepository>());
    });

    test('MockWidgetDataProvider can provide data', () async {
      final repo = MockWidgetDataProvider(
      ProviderContainer().read(widgetRegistryProvider),
    );
      final data = await repo.getData('weather', {});
      expect(data, isNotNull);
      expect(data['data'], isNotNull);
    });

    test('MockWidgetDataProvider supports refresh', () async {
      final repo = MockWidgetDataProvider(
      ProviderContainer().read(widgetRegistryProvider),
    );
      await repo.getData('weather', {});
      final data2 = await repo.refresh('weather', {});
      expect(data2, isNotNull);
    });
  });
}