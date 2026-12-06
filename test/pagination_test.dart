import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/application/pagination_provider.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_type_ids.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  test('pagination: no load more with 2 widgets', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Wait for initial async load
    await Future.delayed(const Duration(milliseconds: 100));

    // Set 2 widgets directly on the notifier
    final notifier = container.read(dashboardWidgetsProvider.notifier);
    notifier.setWidgets([
      const WidgetInstance(id: '1', widgetType: WidgetTypeIds.weather, size: WidgetSize.medium),
      const WidgetInstance(id: '2', widgetType: WidgetTypeIds.proteinTracker, size: WidgetSize.medium),
    ]);

    // With 2 widgets, should not show load more
    final hasMore = container.read(hasMoreWidgetsProvider);
    expect(hasMore, false, reason: 'Should not show load more with only 2 widgets');
  });

  test('pagination: load more appears with 20 widgets', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Wait for initial async load
    await Future.delayed(const Duration(milliseconds: 100));

    // Set 20 widgets
    final notifier = container.read(dashboardWidgetsProvider.notifier);
    final widgets = List.generate(
      20,
      (i) => WidgetInstance(
        id: 'w$i',
        widgetType: WidgetTypeIds.weather,
        size: WidgetSize.medium,
      ),
    );
    notifier.setWidgets(widgets);

    // With 20 widgets, should show load more (page size is 12)
    final hasMore = container.read(hasMoreWidgetsProvider);
    expect(hasMore, true, reason: 'Should show load more with 20 widgets');

    // Load more should increase visible count
    container.read(paginationStateProvider.notifier).loadMore();
    final visible = container.read(visibleWidgetsProvider);
    expect(visible.length, 20, reason: 'All 20 should be visible after load more');
  });

  test('pagination: visible count increases on load more', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Wait for initial async load
    await Future.delayed(const Duration(milliseconds: 100));

    // Set 30 widgets (enough for 3 pages)
    final notifier = container.read(dashboardWidgetsProvider.notifier);
    final widgets = List.generate(
      30,
      (i) => WidgetInstance(
        id: 'w$i',
        widgetType: WidgetTypeIds.weather,
        size: WidgetSize.medium,
      ),
    );
    notifier.setWidgets(widgets);

    // Initially shows 12
    var visible = container.read(visibleWidgetsProvider);
    expect(visible.length, 12);

    // After first load more: 24
    container.read(paginationStateProvider.notifier).loadMore();
    visible = container.read(visibleWidgetsProvider);
    expect(visible.length, 24);

    // After second load more: all 30
    container.read(paginationStateProvider.notifier).loadMore();
    visible = container.read(visibleWidgetsProvider);
    expect(visible.length, 30);
  });
}