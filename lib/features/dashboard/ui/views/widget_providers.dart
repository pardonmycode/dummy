import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/widgets/data/widget_data_repository_provider.dart';
import 'package:widgetly/features/widgets/framework/widget_providers.dart';

/// Memoized data provider — caches the Future per widget instance
/// so rebuilds don't trigger new fetches. Uses select to only watch
/// the specific instance by ID to avoid reloading all widgets on changes.
final widgetDataProvider = FutureProvider.autoDispose.family<
    Map<String, dynamic>?, String>((ref, instanceId) async {
  final instance = ref.watch(
    dashboardWidgetsProvider.select((state) {
      final widgets = state.value?.widgets ?? [];
      return widgets.firstWhere(
        (w) => w.id == instanceId,
        orElse: () => throw StateError('Widget $instanceId not found'),
      );
    }),
  );
  final repository = ref.watch(widgetDataRepositoryProvider);
  final data = await repository.getData(instance.widgetType, instance.config);

  final cache = ref.watch(widgetLocalCacheProvider);
  if (data['status'] == 'unavailable') {
    // The backend has no data for this widget: show "No data"
    await cache.clearCache(
      widgetType: instance.widgetType,
      instanceId: instance.id,
    );
    return null;
  }

  // Save to local cache
  await cache.setCachedData(
    widgetType: instance.widgetType,
    instanceId: instance.id,
    data: data,
  );

  return data;
});

/// Cached data provider — returns cached data while main provider loads.
/// Uses FutureProvider to memoize the cache lookup.
final widgetCacheDataProvider = FutureProvider.autoDispose.family<
    Map<String, dynamic>?, String>((ref, instanceId) async {
  final instance = ref.watch(
    dashboardWidgetsProvider.select((state) {
      final widgets = state.value?.widgets ?? [];
      return widgets.firstWhere(
        (w) => w.id == instanceId,
        orElse: () => throw StateError('Widget $instanceId not found'),
      );
    }),
  );
  final cache = ref.watch(widgetLocalCacheProvider);
  return cache.getCachedData(
    widgetType: instance.widgetType,
    instanceId: instance.id,
  );
});