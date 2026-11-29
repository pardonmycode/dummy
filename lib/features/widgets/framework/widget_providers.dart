import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/features/widgets/framework/widget_local_cache.dart';
import 'package:widgetly/features/widgets/framework/widget_schema_migration.dart';

/// Provider for the widget local cache.
final widgetLocalCacheProvider = Provider<WidgetLocalCache>((ref) {
  return WidgetLocalCache();
});

/// Provider for the widget migration registry.
final widgetMigrationRegistryProvider = Provider<WidgetMigrationRegistry>((ref) {
  final registry = WidgetMigrationRegistry();
  registerDefaultMigrations(registry);
  return registry;
});