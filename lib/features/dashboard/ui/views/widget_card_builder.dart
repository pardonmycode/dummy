import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/features/widgets/framework/widget_definition.dart';
import 'package:widgetly/features/widgets/framework/widget_data.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';
import 'package:widgetly/features/dashboard/ui/views/widget_providers.dart'
    show widgetDataProvider, widgetCacheDataProvider;
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/widgets/data/widget_data_repository_provider.dart';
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

  final repository = ref.watch(widgetDataRepositoryProvider);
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
    onQuickAdd: repository.supportsEntries(instance.widgetType)
        ? (type, entry) async {
            try {
              await repository.addEntry(type, instance.id, entry);
              if (context.mounted) {
                ref.invalidate(widgetDataProvider(instance.id));
              }
            } catch (e) {
              debugPrint('[Dashboard] Saving entry failed: $e');
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.entrySaveFailed)),
              );
            }
          }
        : null,
    onRefresh: () {
      ref.invalidate(widgetDataProvider(instance.id));
    },
  );
}
