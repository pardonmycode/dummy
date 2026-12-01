import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';
import 'package:widgetly/features/widgets/framework/widget_type_ids.dart';

void showTemplates(
  BuildContext context,
  WidgetRef ref,
) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.templates, style: AppTheme.titleMedium),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.fitness_center),
              title: Text(context.l10n.fitnessTemplate),
              subtitle: Text(context.l10n.fitnessTemplateDesc),
              onTap: () {
                Navigator.pop(ctx);
                ref.read(dashboardWidgetsProvider.notifier).setWidgets([
                  WidgetInstance.create(
                    widgetType: WidgetTypeIds.stepsTracker,
                    config: {},
                  ),
                  WidgetInstance.create(
                    widgetType: WidgetTypeIds.proteinTracker,
                    config: {'goal': 150},
                  ),
                  WidgetInstance.create(
                    widgetType: WidgetTypeIds.waterTracker,
                    config: {},
                  ),
                  WidgetInstance.create(
                    widgetType: WidgetTypeIds.weightTracker,
                    config: {},
                  ),
                ]);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.l10n.fitnessTemplateApplied)),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.work),
              title: Text(context.l10n.workTemplate),
              subtitle: Text(context.l10n.workTemplateDesc),
              onTap: () {
                Navigator.pop(ctx);
                ref.read(dashboardWidgetsProvider.notifier).setWidgets([
                  WidgetInstance.create(widgetType: WidgetTypeIds.tasks, config: {}),
                  WidgetInstance.create(widgetType: WidgetTypeIds.calendar, config: {}),
                  WidgetInstance.create(widgetType: WidgetTypeIds.quickNotes, config: {}),
                ]);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.l10n.workTemplateApplied)),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.local_fire_department),
              title: Text(context.l10n.weatherTemplate),
              subtitle: Text(context.l10n.weatherTemplateDesc),
              onTap: () {
                Navigator.pop(ctx);
                ref.read(dashboardWidgetsProvider.notifier).setWidgets([
                  WidgetInstance.create(
                    widgetType: WidgetTypeIds.weather,
                    config: {'location': 'Berlin'},
                  ),
                ]);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.l10n.weatherTemplateApplied)),
                );
              },
            ),
          ],
        ),
      );
    },
  );
}
