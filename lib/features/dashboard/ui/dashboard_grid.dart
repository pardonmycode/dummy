import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';

import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/application/pagination_provider.dart';
import 'package:widgetly/features/dashboard/ui/widget_card_builder.dart'
    show buildWidgetCard;
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';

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

/// The dashboard: widgets in a grid, sized S = 1x1, M = 2x1, L = 2x2 cells.
/// Long-press a widget and drop it on another to take that one's place.
class DashboardGrid extends ConsumerWidget {
  const DashboardGrid({super.key, required this.screenWidth});

  final double screenWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registry = ref.watch(widgetRegistryProvider);
    final columns = ResponsiveGridConfig.getColumns(screenWidth);
    final visibleWidgets = ref.watch(visibleWidgetsProvider);
    final hasMore = ref.watch(hasMoreWidgetsProvider);

    return SingleChildScrollView(
      // Pull to refresh must work even when the widgets don't fill the screen
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          StaggeredGrid.count(
            crossAxisCount: columns,
            mainAxisSpacing: AppTheme.spacingSm,
            crossAxisSpacing: AppTheme.spacingSm,
            children: [
              for (final instance in visibleWidgets)
                _tile(
                  instance,
                  columns,
                  DashboardGridTile(
                    instance: instance,
                    child: switch (registry.get(instance.widgetType)) {
                      final definition? =>
                        buildWidgetCard(context, ref, instance, definition),
                      null => _Placeholder(type: instance.widgetType),
                    },
                  ),
                ),
            ],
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

  /// A grid tile with a size-appropriate span.
  static StaggeredGridTile _tile(
    WidgetInstance instance,
    int columns,
    Widget child,
  ) {
    var crossAxisCellCount = 1;
    var mainAxisCellCount = 1;

    if (instance.size == WidgetSize.medium && columns >= 2) {
      crossAxisCellCount = 2;
    } else if (instance.size == WidgetSize.large) {
      crossAxisCellCount = columns >= 4 ? 4 : columns;
      mainAxisCellCount = 2;
    }

    return StaggeredGridTile.count(
      key: Key(instance.id),
      crossAxisCellCount: crossAxisCellCount,
      mainAxisCellCount: mainAxisCellCount,
      child: child,
    );
  }
}

/// Makes a grid tile draggable (after a long press) and a drop target.
class DashboardGridTile extends ConsumerWidget {
  const DashboardGridTile({
    super.key,
    required this.instance,
    required this.child,
  });

  final WidgetInstance instance;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) => DragTarget<String>(
        onWillAcceptWithDetails: (details) => details.data != instance.id,
        onAcceptWithDetails: (details) => ref
            .read(dashboardWidgetsProvider.notifier)
            .moveWidgetTo(details.data, instance.id),
        builder: (context, candidates, _) => LongPressDraggable<String>(
          data: instance.id,
          hapticFeedbackOnStart: true,
          feedback: Material(
            type: MaterialType.transparency,
            child: SizedBox(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: Opacity(opacity: 0.85, child: child),
            ),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: child),
          child: Semantics(
            hint: context.l10n.moveWidgetHint,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: candidates.isEmpty
                    ? null
                    : Border.all(color: context.colors.primary, width: 2),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.extension, size: 48, color: context.colors.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(context.l10n.widgetType(type), style: AppTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
