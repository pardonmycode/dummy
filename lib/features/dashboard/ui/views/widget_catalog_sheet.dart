import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/dashboard/ui/views/providers.dart';
import 'package:widgetly/features/widgets/framework/widget_registry.dart';

void showWidgetCatalogSheet(BuildContext context, WidgetRef ref) {
  final registry = ref.read(widgetRegistryProvider);
  final widgets = registry.getAll();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.addWidgets, style: AppTheme.titleMedium),
            const SizedBox(height: 16),
            ...widgets.map((def) {
              return ListTile(
                leading: Icon(def.icon, color: def.color),
                title: Text(def.name),
                subtitle: Text(def.description),
                trailing: const Icon(Icons.add, color: AppTheme.primary),
                onTap: () {
                  final current = ref.read(dashboardWidgetsProvider);
                  pushUndo(ref, current);
                  ref
                      .read(dashboardWidgetsProvider.notifier)
                      .addWidget(def.id);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      );
    },
  );
}
