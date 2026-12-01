import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/core/services/auth_client.dart';
import 'package:widgetly/features/widgets/framework/api_widget_data_repository.dart';
import 'package:widgetly/features/widgets/framework/mock_widget_data_provider.dart';
import 'package:widgetly/features/widgets/framework/widget_data_repository.dart';
import 'package:widgetly/features/widgets/registry.dart';

/// Backend data if the app was built with USE_API, otherwise sample data.
final widgetDataRepositoryProvider = Provider<WidgetDataRepository>((ref) {
  if (kUseApi) {
    debugPrint('[Provider] Using API data source: ${AppConfig.apiBaseUrl}');
    return ApiWidgetDataRepository(
      baseUrl: AppConfig.apiBaseUrl,
      client: ref.watch(authClientProvider),
    );
  }
  debugPrint('[Provider] Using sample data');
  return MockWidgetDataProvider(ref.watch(widgetRegistryProvider));
});
