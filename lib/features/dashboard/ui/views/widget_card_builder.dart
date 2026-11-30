import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetly/features/widgets/framework/widget_definition.dart';
import 'package:widgetly/features/widgets/framework/widget_data.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';
import 'package:widgetly/features/widgets/framework/widget_schema_validator.dart';
import 'package:widgetly/features/dashboard/ui/views/widget_providers.dart'
    show widgetDataProvider, widgetCacheDataProvider;
import 'package:widgetly/features/dashboard/ui/views/providers.dart'
    show dashboardWidgetsProvider;
import 'package:widgetly/features/widgets/ui/base/widget_card.dart'
    show WidgetCard, showWidgetConfigDialog;

/// Build a widget card from an instance and definition.
Widget buildWidgetCard(
  BuildContext context,
  WidgetRef ref,
  WidgetInstance instance,
  WidgetDefinition<dynamic> definition,
) {
  // Watch the provider directly instead of using FutureBuilder
  // so that invalidation triggers a refresh
  final snapshot = ref.watch(widgetDataProvider(instance.id));

  if (snapshot.isLoading) {
    // Watch cache provider instead of creating FutureBuilder
    final cacheSnapshot = ref.watch(widgetCacheDataProvider(instance.id));
    if (cacheSnapshot.hasValue && cacheSnapshot.value != null) {
      return WidgetCard(
        definition: definition,
        instance: instance,
        data: WidgetData.fromJson(cacheSnapshot.value!),
        state: WidgetDataState.stale,
        config: WidgetConfig(instance.config),
        onConfigure: () {
          showWidgetConfigDialog(
            context: context,
            definition: definition,
            instance: instance,
            onConfigSaved: (id, config) {
              ref
                  .read(dashboardWidgetsProvider.notifier)
                  .updateConfig(id, config);
            },
          );
        },
        onRefresh: () {
          ref.invalidate(widgetDataProvider(instance.id));
        },
      );
    }
    return WidgetCard(
      definition: definition,
      instance: instance,
      data: null,
      state: WidgetDataState.loading,
      config: WidgetConfig(instance.config),
    );
  }

  if (snapshot.hasError) {
    return WidgetCard(
      definition: definition,
      instance: instance,
      data: null,
      state: WidgetDataState.error,
      config: WidgetConfig(instance.config),
    );
  }

  final rawJson = snapshot.value;
  if (rawJson == null) {
    return WidgetCard(
      definition: definition,
      instance: instance,
      data: null,
      state: WidgetDataState.empty,
      config: WidgetConfig(instance.config),
    );
  }

  // Validate data against schema before rendering
  final validationErrors = validateWidgetData(instance.widgetType, rawJson);

  if (validationErrors != null && validationErrors.isNotEmpty) {
    return WidgetCard(
      definition: definition,
      instance: instance,
      data: null,
      state: WidgetDataState.error,
      config: WidgetConfig(instance.config),
      validationErrors: validationErrors,
      onRefresh: () {
        ref.invalidate(widgetDataProvider(instance.id));
      },
    );
  }

  return WidgetCard(
    definition: definition,
    instance: instance,
    data: WidgetData.fromJson(rawJson),
    state: WidgetDataState.ready,
    config: WidgetConfig(instance.config),
    onConfigure: () {
      showWidgetConfigDialog(
        context: context,
        definition: definition,
        instance: instance,
        onConfigSaved: (id, config) {
          ref
              .read(dashboardWidgetsProvider.notifier)
              .updateConfig(id, config);
        },
      );
    },
    onRefresh: () {
      ref.invalidate(widgetDataProvider(instance.id));
    },
  );
}
