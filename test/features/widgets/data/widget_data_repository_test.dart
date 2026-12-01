import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:widgetly/features/widgets/core/widget_data_repository.dart';
import 'package:widgetly/features/widgets/data/mock_widget_data_repository.dart';
import 'package:widgetly/features/widgets/data/api_widget_data_repository.dart';
import 'package:widgetly/core/services/auth_client.dart';
import 'package:widgetly/core/services/auth_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('WidgetDataRepository interface', () {
    test('MockWidgetDataRepository implements WidgetDataRepository', () {
      final repo = MockWidgetDataRepository(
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

    test('MockWidgetDataRepository can provide data', () async {
      final repo = MockWidgetDataRepository(
      ProviderContainer().read(widgetRegistryProvider),
    );
      final data = await repo.getData('weather', {});
      expect(data, isNotNull);
      expect(data['data'], isNotNull);
    });

    test('MockWidgetDataRepository supports refresh', () async {
      final repo = MockWidgetDataRepository(
      ProviderContainer().read(widgetRegistryProvider),
    );
      await repo.getData('weather', {});
      final data2 = await repo.refresh('weather', {});
      expect(data2, isNotNull);
    });
  });
}