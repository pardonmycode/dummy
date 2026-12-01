import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetly/features/widgets/framework/widget_definition.dart';
import 'package:widgetly/features/widgets/framework/widget_type_ids.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/ui/views/dashboard_view.dart';
import 'package:widgetly/generated/app_localizations.dart';
import 'test_helpers.dart';

void main() {
  setUp(setupTestEnvironment);
  tearDown(teardownTestEnvironment);

  // Helper to get widgets from the async provider
  List<WidgetInstance> getWidgets(ProviderContainer container) {
    final state = container.read(dashboardWidgetsProvider);
    return state.value?.widgets ?? [];
  }

  group('Widget instance serialization', () {
    test('WidgetInstance can be serialized and deserialized', () {
      const instance = WidgetInstance(
        widgetType: WidgetTypeIds.weather,
        size: WidgetSize.medium,
        config: {'location': 'Berlin'},
      );

      final json = instance.toJson();
      final restored = WidgetInstance.fromJson(json);

      expect(restored.widgetType, WidgetTypeIds.weather);
      expect(restored.size, WidgetSize.medium);
      expect(restored.config['location'], 'Berlin');
    });

    test('WidgetInstance handles missing fields', () {
      // Should not throw with minimal data
      final instance = WidgetInstance.fromJson({
        'widgetType': WidgetTypeIds.weather,
      });

      expect(instance.widgetType, WidgetTypeIds.weather);
      expect(instance.config, isNotNull);
    });

    test('WidgetInstance clone creates new ID', () {
      const instance = WidgetInstance(
        widgetType: WidgetTypeIds.weather,
        config: {'location': 'Berlin'},
      );

      final clone = instance.clone();

      expect(clone.id, isNot(instance.id));
      expect(clone.widgetType, instance.widgetType);
      expect(clone.config['location'], instance.config['location']);
    });
  });

  group('Dashboard widgets notifier', () {
    test('Can add widget', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Wait for initial async load
      await Future.delayed(const Duration(milliseconds: 100));

      final notifier = container.read(dashboardWidgetsProvider.notifier);
      final initialCount = getWidgets(container).length;
      notifier.addWidget(WidgetTypeIds.weather);
      expect(getWidgets(container).length, initialCount + 1);
      expect(
        getWidgets(container).last.widgetType,
        WidgetTypeIds.weather,
      );
    });

    test('Can remove widget', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Wait for initial async load
      await Future.delayed(const Duration(milliseconds: 100));

      final notifier = container.read(dashboardWidgetsProvider.notifier);
      notifier.addWidget(WidgetTypeIds.weather);
      final id = getWidgets(container).last.id;
      notifier.removeWidget(id);

      expect(
        getWidgets(container).any((w) => w.id == id),
        false,
      );
    });

    test('Can update widget config', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Wait for initial async load
      await Future.delayed(const Duration(milliseconds: 100));

      final notifier = container.read(dashboardWidgetsProvider.notifier);
      notifier.addWidget(WidgetTypeIds.weather, config: {'location': 'Berlin'});

      // Get widgets and update last one
      final widgets = getWidgets(container);
      if (widgets.isNotEmpty) {
        final id = widgets.last.id;
        // Should not throw
        expect(() => notifier.updateConfig(id, {'location': 'München'}),
            returnsNormally);
      }
    });

    test('Can duplicate widget', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Wait for initial async load
      await Future.delayed(const Duration(milliseconds: 100));

      final notifier = container.read(dashboardWidgetsProvider.notifier);
      notifier.addWidget(WidgetTypeIds.weather);
      final widgets = getWidgets(container);
      final id = widgets.last.id;
      notifier.duplicateWidget(id);

      final newWidgets = getWidgets(container);
      expect(
        newWidgets.where((w) => w.widgetType == WidgetTypeIds.weather).length,
        widgets.where((w) => w.widgetType == WidgetTypeIds.weather).length + 1,
      );
    });
  });

  group('Dashboard view integration', () {
    testWidgets('Dashboard renders without errors', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3.0;

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('de')],
            home: DashboardView(),
          ),
        ),
      );

      // Wait for async operations
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Should render without errors
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });
}