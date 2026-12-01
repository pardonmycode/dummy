import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetly/features/widgets/framework/mock_widget_data_provider.dart';
import 'package:widgetly/features/widgets/framework/widget_type_ids.dart';

void main() {
  group('Mock data provider - missing widget types', () {
    late MockWidgetDataProvider provider;

    setUp(() {
      provider = MockWidgetDataProvider(
      ProviderContainer().read(widgetRegistryProvider),
    );
    });

    test('parties widget returns mock data', () async {
      final data = await provider.getData(WidgetTypeIds.parties, {});
      expect(data, isNotNull);
      expect(data['data'], isNotNull);
      expect(data['data']['events'], isA<List>());
      expect(data['data']['events'].length, greaterThan(0));
    });

    test('carbs_tracker widget returns mock data', () async {
      final data = await provider.getData(WidgetTypeIds.carbsTracker, {});
      expect(data, isNotNull);
      expect(data['data'], isNotNull);
      expect(data['data']['entries'], isNotEmpty);
    });

    test('water_tracker widget returns mock data', () async {
      final data = await provider.getData(WidgetTypeIds.waterTracker, {});
      expect(data, isNotNull);
      expect(data['data'], isNotNull);
      expect(data['data']['entries'], isNotEmpty);
    });

    test('steps_tracker widget returns mock data', () async {
      final data = await provider.getData(WidgetTypeIds.stepsTracker, {});
      expect(data, isNotNull);
      expect(data['data'], isNotNull);
      expect(data['data']['goal'], isNotNull);
    });
  });
}