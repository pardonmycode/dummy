import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/application/dashboard_ui_state.dart';
import 'package:widgetly/features/dashboard/application/widget_data_providers.dart'
    show widgetDataProvider;
import 'package:widgetly/features/dashboard/ui/dashboard_edit_list.dart';
import 'package:widgetly/features/dashboard/ui/dashboard_grid.dart';
import 'package:widgetly/features/dashboard/ui/import_layout_dialog.dart';
import 'package:widgetly/features/dashboard/ui/share_layout_dialog.dart';
import 'package:widgetly/features/dashboard/ui/sync_options_sheet.dart';
import 'package:widgetly/features/dashboard/ui/template_sheet.dart';
import 'package:widgetly/features/dashboard/ui/widget_catalog_sheet.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';

/// The dashboard page: app bar actions, then the grid or, in edit mode, the list.
class DashboardView extends ConsumerWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = scheme.surfaceContainerHighest;
    final dashboardState = ref.watch(dashboardWidgetsProvider);
    final isEditing = ref.watch(isEditingProvider);

    // P3: Use .when() to handle loading state with a spinner
    return dashboardState.when(
      loading: () => Scaffold(
        backgroundColor: bg,
        appBar: AppBar(title: Text(context.l10n.myDashboard)),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => Scaffold(
        backgroundColor: bg,
        appBar: AppBar(title: Text(context.l10n.myDashboard)),
        body: Center(
          child: Text(context.l10n.errorLoadingDashboard(error.toString())),
        ),
      ),
      data: (state) => Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        leading: ref.watch(appConfigProvider).useApi
            ? IconButton(
                key: const Key('open_settings'),
                icon: const Icon(Icons.account_circle),
                onPressed: () => unawaited(context.push('/settings')),
                tooltip: context.l10n.settings,
              )
            : null,
        title: Text(context.l10n.myDashboard),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareLayout(context, ref),
            tooltip: context.l10n.shareLayout,
          ),
          IconButton(
            icon: const Icon(Icons.import_contacts),
            onPressed: () => _importLayout(context, ref),
            tooltip: context.l10n.importLayoutTooltip,
          ),
          IconButton(
            icon: ref.watch(isSyncingProvider)
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_sync),
            onPressed: ref.watch(isSyncingProvider)
                ? null
                : () => _showSyncOptions(context, ref),
            tooltip: context.l10n.sync,
          ),
          IconButton(
            icon: const Icon(Icons.grid_on),
            onPressed: () => _showTemplates(context, ref),
            tooltip: context.l10n.templates,
          ),
          if (isEditing)
            // Q8: Disable undo/redo buttons when not possible
            IconButton(
              icon: const Icon(Icons.undo),
              onPressed: state.canUndo ? () => _undo(ref) : null,
              tooltip: context.l10n.undo,
            ),
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.redo),
              onPressed: state.canRedo ? () => _redo(ref) : null,
              tooltip: context.l10n.redo,
            ),
          IconButton(
            icon: Icon(isEditing ? Icons.check : Icons.edit),
            onPressed: () {
              ref.read(isEditingProvider.notifier).toggle();
              if (isEditing) {
                // Exiting edit mode — state already persisted by DashboardWidgetsNotifier
              }
            },
            tooltip: isEditing ? context.l10n.done : context.l10n.edit,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showWidgetCatalog(context, ref),
            tooltip: context.l10n.addWidget,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          try {
            // Refresh all widget data by invalidating all providers
            for (final widget in state.widgets) {
              ref.invalidate(widgetDataProvider(widget.id));
            }
            // Wait for all refreshes to complete
            await Future.wait([
              for (final widget in state.widgets)
                ref.read(widgetDataProvider(widget.id).future),
            ]);
          } catch (e) {
            debugPrint('[Dashboard] Refresh failed: $e');
          }
        },
        child: isEditing
            ? DashboardEditList(widgets: state.widgets)
            : LayoutBuilder(
                builder: (context, constraints) =>
                    DashboardGrid(screenWidth: constraints.maxWidth),
              ),
      ),
    ),
    );
  }

  void _undo(WidgetRef ref) {
    ref.read(dashboardWidgetsProvider.notifier).undo();
  }

  void _redo(WidgetRef ref) {
    ref.read(dashboardWidgetsProvider.notifier).redo();
  }

  void _showWidgetCatalog(BuildContext context, WidgetRef ref) {
    showWidgetCatalogSheet(context, ref);
  }

  void _shareLayout(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.read(dashboardWidgetsProvider);
    final widgets = dashboardState.value?.widgets ?? [];
    showShareLayoutDialog(context, ref, widgets);
  }

  void _importLayout(BuildContext context, WidgetRef ref) {
    showImportLayoutDialog(context, ref);
  }

  void _showSyncOptions(BuildContext context, WidgetRef ref) {
    showSyncOptions(context, ref);
  }

  void _showTemplates(BuildContext context, WidgetRef ref) {
    showTemplates(context, ref);
  }
}
