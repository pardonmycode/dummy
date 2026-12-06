import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/widgets/core/widget_type_ids.dart';

/// Replaces the dashboard with a template. The snack bar offers undo,
/// so no confirmation dialog is needed.
void _applyTemplate(
  BuildContext context,
  BuildContext sheetContext,
  WidgetRef ref,
  String appliedText,
  List<WidgetInstance> widgets,
) {
  final messenger = ScaffoldMessenger.of(context);
  final undoText = context.l10n.undo;
  final notifier = ref.read(dashboardWidgetsProvider.notifier);
  Navigator.pop(sheetContext);
  notifier.setWidgets(widgets);
  messenger.showSnackBar(
    SnackBar(
      content: Text(appliedText),
      action: SnackBarAction(label: undoText, onPressed: notifier.undo),
    ),
  );
}

void showTemplates(
  BuildContext context,
  WidgetRef ref,
) {
  unawaited(showModalBottomSheet<void>(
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
              onTap: () => _applyTemplate(
                context,
                ctx,
                ref,
                context.l10n.fitnessTemplateApplied,
                [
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
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.work),
              title: Text(context.l10n.workTemplate),
              subtitle: Text(context.l10n.workTemplateDesc),
              onTap: () => _applyTemplate(
                context,
                ctx,
                ref,
                context.l10n.workTemplateApplied,
                [
                  WidgetInstance.create(widgetType: WidgetTypeIds.tasks, config: {}),
                  WidgetInstance.create(widgetType: WidgetTypeIds.calendar, config: {}),
                  WidgetInstance.create(widgetType: WidgetTypeIds.quickNotes, config: {}),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.local_fire_department),
              title: Text(context.l10n.weatherTemplate),
              subtitle: Text(context.l10n.weatherTemplateDesc),
              onTap: () => _applyTemplate(
                context,
                ctx,
                ref,
                context.l10n.weatherTemplateApplied,
                [
                  WidgetInstance.create(
                    widgetType: WidgetTypeIds.weather,
                    config: {'location': 'Berlin'},
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  ));
}
