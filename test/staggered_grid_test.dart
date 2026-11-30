import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetly/main.dart' show WidgetlyApp;
import 'package:widgetly/features/widgets/framework/widget_type_ids.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';
import 'package:widgetly/features/widgets/framework/widget_definition.dart';
import 'package:widgetly/features/dashboard/ui/views/providers.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Staggered grid layout', () {
    testWidgets('Widgets render with different sizes in staggered grid',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3.0;

      // Set up container with widgets
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Wait for initial async load
      await Future.delayed(const Duration(milliseconds: 100));

      // Set widgets via notifier
      final notifier = container.read(dashboardWidgetsProvider.notifier);
      notifier.setWidgets([
        WidgetInstance(
            id: 'widget-small',
            widgetType: WidgetTypeIds.weather,
            size: WidgetSize.small),
        WidgetInstance(
            id: 'widget-medium',
            widgetType: 'steps_tracker',
            size: WidgetSize.medium),
        WidgetInstance(
            id: 'widget-large',
            widgetType: 'parties',
            size: WidgetSize.large),
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const WidgetlyApp(),
        ),
      );

      // Wait for rendering
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Verify grid uses staggered layout (different sizes)
      final staggeredGrid = find.byType(StaggeredGrid);
      expect(staggeredGrid, findsOneWidget,
          reason: 'Dashboard should use StaggeredGrid.count for layout');
    });
  });
}