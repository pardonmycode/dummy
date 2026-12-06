import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';

/// Edit mode: a list to reorder, resize, duplicate and remove widgets.
class DashboardEditList extends ConsumerWidget {
  const DashboardEditList({super.key, required this.widgets});

  final List<WidgetInstance> widgets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registry = ref.watch(widgetRegistryProvider);
    final scheme = context.colors;
    final notifier = ref.read(dashboardWidgetsProvider.notifier);

    return ReorderableListView(
      padding: const EdgeInsets.all(AppTheme.spacingSm),
      // newIndex already accounts for the removed item
      onReorderItem: notifier.moveWidget,
      children: [
        for (final instance in widgets)
          Card(
            key: Key(instance.id),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  if (registry.get(instance.widgetType) case final definition?) ...[
                    Icon(definition.icon, color: definition.color),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(definition.name, style: AppTheme.titleSmall),
                          Text(definition.description, style: AppTheme.bodySmall),
                        ],
                      ),
                    ),
                  ] else
                    const Spacer(),
                  Icon(Icons.drag_handle, color: scheme.onSurfaceVariant),
                  PopupMenuButton<WidgetSize>(
                    icon: Icon(Icons.format_size, color: scheme.onSurfaceVariant),
                    onSelected: (size) => notifier.resizeWidget(instance.id, size),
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
                    tooltip: context.l10n.duplicate,
                    onPressed: () => notifier.duplicateWidget(instance.id),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: scheme.error),
                    tooltip: context.l10n.remove,
                    onPressed: () => notifier.removeWidget(instance.id),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
