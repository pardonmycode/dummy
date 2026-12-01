import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';
import 'package:widgetly/features/widgets/framework/widget_type_ids.dart';

void main() {
  group('Template widget IDs', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('fitness template uses correct widget type IDs', () {
      // Simulate what the fitness template does
      final widgets = [
        const WidgetInstance(widgetType: WidgetTypeIds.stepsTracker, config: {}),
        const WidgetInstance(widgetType: WidgetTypeIds.proteinTracker, config: {'goal': 150}),
        const WidgetInstance(widgetType: WidgetTypeIds.waterTracker, config: {}),
        const WidgetInstance(widgetType: WidgetTypeIds.weightTracker, config: {}),
      ];

      // All widget types should be recognized by the registry
      final registry = container.read(widgetRegistryProvider);
      for (final w in widgets) {
        final def = registry.get(w.widgetType);
        expect(
          def,
          isNotNull,
          reason: 'Widget type ${w.widgetType} should be registered',
        );
      }
    });

    test('the registry contains exactly the widgets in WidgetTypeIds.all', () {
      final ids = container
          .read(widgetRegistryProvider)
          .getAll()
          .map((definition) => definition.id);

      expect(ids, unorderedEquals(WidgetTypeIds.all));
    });
  });
}
