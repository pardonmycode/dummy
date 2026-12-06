import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/dashboard/application/widget_data_providers.dart'
    show widgetDataProvider, widgetCacheDataProvider;
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/widgets/data/api_errors.dart';
import 'package:widgetly/features/widgets/data/widget_data_repository_provider.dart';
import 'package:widgetly/features/widgets/ui/card/widget_card.dart'
    show WidgetCard, showWidgetConfigDialog;

/// What a tile (or the detail page) of [instanceId] shows right now.
typedef ShownWidgetData = ({WidgetData? data, WidgetDataState state});

/// The data and state for a widget, from the request and the local cache.
///
/// - Failed because the server or the network did not answer (offline,
///   timeout, 5xx, an AI error): the cached data as `offline` (R2-M1).
///   Riverpod retries a failed request on its own; while it does, the
///   tile keeps showing the failure, not a spinner.
/// - Failed because the request itself is wrong (4xx, unreadable answer):
///   `error`, so the user sees that the settings need a look.
/// - Loading: the cached data as `stale`, else `loading`.
ShownWidgetData watchShownData(WidgetRef ref, String instanceId) {
  final snapshot = ref.watch(widgetDataProvider(instanceId));
  if (snapshot.isLoading || snapshot.hasError) {
    final cached = ref.watch(widgetCacheDataProvider(instanceId)).value;
    if (snapshot.hasError) {
      if (cached != null && isTemporaryFailure(snapshot.error)) {
        return (data: WidgetData.fromJson(cached), state: WidgetDataState.offline);
      }
      return (data: null, state: WidgetDataState.error);
    }
    return cached != null
        ? (data: WidgetData.fromJson(cached), state: WidgetDataState.stale)
        : (data: null, state: WidgetDataState.loading);
  }
  final rawJson = snapshot.value;
  if (rawJson == null) return (data: null, state: WidgetDataState.empty);
  return (data: WidgetData.fromJson(rawJson), state: WidgetDataState.ready);
}

/// True if the request may work later without changes: no network, a
/// timeout, a server error, or a backend that could not load the data.
bool isTemporaryFailure(Object? error) => switch (error) {
      ApiHttpError(:final statusCode) => statusCode >= 500 || statusCode == 429,
      ApiParseError() => false,
      _ => true,
    };

/// Opens the configuration dialog of [instance].
void configureWidget(
  BuildContext context,
  WidgetRef ref,
  WidgetInstance instance,
  WidgetDefinition<dynamic> definition,
) {
  showWidgetConfigDialog(
    context: context,
    definition: definition,
    instance: instance,
    onConfigSaved: (id, config) {
      ref.read(dashboardWidgetsProvider.notifier).updateConfig(id, config);
    },
  );
}

/// Quick add for tracker widgets, or null if the widget has no entries.
void Function(String type, Map<String, dynamic> entry)? quickAddFor(
  BuildContext context,
  WidgetRef ref,
  WidgetInstance instance,
) {
  final repository = ref.watch(widgetDataRepositoryProvider);
  if (!repository.supportsEntries(instance.widgetType)) return null;
  return (type, entry) async {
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
  };
}

/// Build a widget card from an instance and definition.
Widget buildWidgetCard(
  BuildContext context,
  WidgetRef ref,
  WidgetInstance instance,
  WidgetDefinition<dynamic> definition,
) {
  final shown = watchShownData(ref, instance.id);
  final ready = shown.state == WidgetDataState.ready;
  return WidgetCard(
    definition: definition,
    instance: instance,
    data: shown.data,
    state: shown.state,
    config: WidgetConfig(instance.config),
    // Every state can be refreshed and configured, also an error (R2-M1)
    onConfigure: () => configureWidget(context, ref, instance, definition),
    onRefresh: () => ref.invalidate(widgetDataProvider(instance.id)),
    // The detail page shows the widget at full width and text size
    onOpen: () => context.push('/widget/${Uri.encodeComponent(instance.id)}'),
    onQuickAdd: ready ? quickAddFor(context, ref, instance) : null,
  );
}
