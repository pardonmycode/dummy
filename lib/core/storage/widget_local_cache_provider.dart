import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/core/storage/widget_local_cache.dart';

/// Provider for the widget local cache.
final widgetLocalCacheProvider = Provider<WidgetLocalCache>((ref) {
  return WidgetLocalCache();
});