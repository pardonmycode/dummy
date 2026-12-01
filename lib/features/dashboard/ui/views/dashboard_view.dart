import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/dashboard/ui/views/widget_providers.dart'
    show widgetDataProvider;
import 'package:widgetly/features/widgets/framework/widget_definition.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';
import 'package:widgetly/features/widgets/framework/widget_registry.dart';
import 'package:widgetly/features/dashboard/ui/views/widget_card_builder.dart'
    show buildWidgetCard;
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/application/dashboard_ui_state.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:widgetly/features/dashboard/ui/views/pagination_provider.dart';
import 'package:widgetly/features/dashboard/ui/views/share_layout_dialog.dart';
import 'package:widgetly/features/dashboard/ui/views/import_layout_dialog.dart';
import 'package:widgetly/features/dashboard/ui/views/sync_options_sheet.dart';
import 'package:widgetly/features/dashboard/ui/views/template_sheet.dart';
import 'package:widgetly/features/dashboard/ui/views/widget_catalog_sheet.dart';

// Responsive grid configuration
class ResponsiveGridConfig {
  // Breakpoint thresholds for responsive column layout
  static const int kPhonePortraitMaxWidth = 600;
  static const int kPhoneLandscapeMaxWidth = 800;
  static const int kTabletMaxWidth = 1200;

  static int getColumns(double screenWidth) {
    if (screenWidth < kPhonePortraitMaxWidth) return 1; // Phone portrait
    if (screenWidth < kPhoneLandscapeMaxWidth) return 2; // Phone landscape / small tablet
    if (screenWidth < kTabletMaxWidth) return 3; // Tablet
    return 4; // Desktop
  }

  static double getAspectRatio(WidgetSize size, double screenWidth) {
    if (size == WidgetSize.small) return 1.0;
    if (size == WidgetSize.medium) return 1.0;
    if (size == WidgetSize.large) return 1.4;
    return 1.0;
  }
}

// Dashboard view
class DashboardView extends ConsumerWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = scheme.surfaceContainerHighest;
    final dashboardState = ref.watch(dashboardWidgetsProvider);
    final registry = ref.watch(widgetRegistryProvider);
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
          child: Text('Error loading dashboard: $error'),
        ),
      ),
      data: (state) => Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        leading: kUseApi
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            return isEditing
                ? _buildEditingView(
                    context,
                    ref,
                    state.widgets,
                    registry,
                    scheme,
                  )
                : _buildView(
                    context,
                    ref,
                    state.widgets,
                    registry,
                    constraints.maxWidth,
                  );
          },
        ),
      ),
    ),
    );
  }

  Widget _buildView(
    BuildContext context,
    WidgetRef ref,
    List<WidgetInstance> widgets,
    WidgetRegistry registry,
    double screenWidth,
  ) {
    final columns = ResponsiveGridConfig.getColumns(screenWidth);
    final visibleWidgets = ref.watch(visibleWidgetsProvider);
    final hasMore = ref.watch(hasMoreWidgetsProvider);

    return SingleChildScrollView(
      child: Column(
        children: [
          StaggeredGrid.count(
            crossAxisCount: columns,
            mainAxisSpacing: AppTheme.spacingSm,
            crossAxisSpacing: AppTheme.spacingSm,
            children: visibleWidgets.map((instance) {
              final definition = registry.get(instance.widgetType);
              if (definition == null) {
                return _buildStaggeredTile(
                  instance.widgetType,
                  instance.size,
                  columns,
                  _buildPlaceholder(context, instance.widgetType),
                );
              }
              return _buildStaggeredTile(
                instance.id,
                instance.size,
                columns,
                buildWidgetCard(context, ref, instance, definition),
              );
            }).toList(),
          ),
          if (hasMore)
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: ElevatedButton(
                onPressed: () =>
                    ref.read(paginationStateProvider.notifier).loadMore(),
                child: Text(context.l10n.loadMore),
              ),
            ),
        ],
      ),
    );
  }

  /// Build a staggered grid tile with size-appropriate span.
  /// S = 1x1 cell, M = 2x1 cell, L = 2x2 cells.
  StaggeredGridTile _buildStaggeredTile(
    String id,
    WidgetSize size,
    int columns,
    Widget child,
  ) {
    // Determine span based on size and column count
    int crossAxisCellCount = 1;
    int mainAxisCellCount = 1;

    if (size == WidgetSize.medium && columns >= 2) {
      crossAxisCellCount = 2;
    } else if (size == WidgetSize.large) {
      crossAxisCellCount = columns >= 4 ? 4 : columns;
      mainAxisCellCount = 2;
    }

    return StaggeredGridTile.count(
      key: Key(id),
      crossAxisCellCount: crossAxisCellCount,
      mainAxisCellCount: mainAxisCellCount,
      child: child,
    );
  }

  Widget _buildEditingView(
    BuildContext context,
    WidgetRef ref,
    List<WidgetInstance> widgets,
    WidgetRegistry registry,
    ColorScheme scheme,
  ) {
    return ReorderableListView(
      padding: const EdgeInsets.all(AppTheme.spacingSm),
      onReorderItem: (oldIndex, newIndex) {
        // newIndex already accounts for the removed item
        ref
            .read(dashboardWidgetsProvider.notifier)
            .moveWidget(oldIndex, newIndex);
      },
      children: widgets.map((instance) {
        final definition = registry.get(instance.widgetType);
        return Card(
          key: Key(instance.id),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                if (definition != null)
                  Icon(definition.icon, color: definition.color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (definition != null)
                        Text(definition.name, style: AppTheme.titleSmall),
                      if (definition != null)
                        Text(definition.description, style: AppTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.drag_handle,
                    color: scheme.onSurfaceVariant,
                  ),
                  onPressed: null,
                ),
                PopupMenuButton<WidgetSize>(
                  icon: Icon(
                    Icons.format_size,
                    color: scheme.onSurfaceVariant,
                  ),
                  onSelected: (size) {
                    ref
                        .read(dashboardWidgetsProvider.notifier)
                        .resizeWidget(instance.id, size);
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: WidgetSize.small,
                      child: Text(context.l10n.small),
                    ),
                    PopupMenuItem(
                      value: WidgetSize.medium,
                      child: Text(context.l10n.medium),
                    ),
                    PopupMenuItem(
                      value: WidgetSize.large,
                      child: Text(context.l10n.large),
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(Icons.copy, color: scheme.onSurfaceVariant),
                  onPressed: () {
                    ref
                        .read(dashboardWidgetsProvider.notifier)
                        .duplicateWidget(instance.id);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    ref
                        .read(dashboardWidgetsProvider.notifier)
                        .removeWidget(instance.id);
                  },
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  void _undo(WidgetRef ref) {
    ref.read(dashboardWidgetsProvider.notifier).undo();
  }

  void _redo(WidgetRef ref) {
    ref.read(dashboardWidgetsProvider.notifier).redo();
  }

  Widget _buildPlaceholder(BuildContext context, String type) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.extension, size: 48, color: Colors.grey),
            const SizedBox(height: 8),
            Text(context.l10n.widgetType(type), style: AppTheme.bodySmall),
          ],
        ),
      ),
    );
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
