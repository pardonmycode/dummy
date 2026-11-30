import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import "package:widgetly/features/dashboard/ui/views/providers.dart";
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

    test('all WidgetTypeIds constants are registered in the widget registry', () {
      final registry = container.read(widgetRegistryProvider);

      // List of all widget type IDs that should be registered
      final registeredIds = [
        WidgetTypeIds.weather,
        WidgetTypeIds.stepsTracker,
        WidgetTypeIds.sleepTracker,
        WidgetTypeIds.weightTracker,
        WidgetTypeIds.bodyFatTracker,
        WidgetTypeIds.heartRateTracker,
        WidgetTypeIds.activeMinutesTracker,
        WidgetTypeIds.distanceTracker,
        WidgetTypeIds.proteinTracker,
        WidgetTypeIds.carbsTracker,
        WidgetTypeIds.fatTracker,
        WidgetTypeIds.caloriesTracker,
        WidgetTypeIds.fiberTracker,
        WidgetTypeIds.sugarTracker,
        WidgetTypeIds.caffeineTracker,
        WidgetTypeIds.waterTracker,
        WidgetTypeIds.tasks,
        WidgetTypeIds.calendar,
        WidgetTypeIds.quickNotes,
        WidgetTypeIds.parties,
        WidgetTypeIds.moodTracker,
        WidgetTypeIds.stressTracker,
        WidgetTypeIds.screenTimeTracker,
        WidgetTypeIds.medicationsTracker,
        WidgetTypeIds.briefing,
        WidgetTypeIds.customTracker,
      ];

      for (final id in registeredIds) {
        final def = registry.get(id);
        expect(
          def,
          isNotNull,
          reason: 'Widget type $id should be registered in the registry',
        );
      }
    });
  });
}