import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';

/// Tasks widget - shows today's important tasks.
class TasksWidget extends WidgetDefinition<Map<String, dynamic>> {
  @override
  String get id => 'tasks';

  @override
  String get name => 'Aufgaben';

  @override
  String get description => 'Heutige wichtige Aufgaben';

  @override
  String get category => 'Produktivität';

  @override
  Map<String, dynamic> get sampleData => const {
    'tasks': [
      {
        'title': 'Einkaufen für die Woche',
        'time': '10:00',
        'priority': 'high',
      },
      {
        'title': 'Projektbericht fertigstellen',
        'time': '12:00',
        'priority': 'high',
      },
      {'title': 'E-Mails beantworten', 'time': '14:00'},
      {'title': 'Abendessen vorbereiten', 'time': '18:00'},
    ],
    'completed': 2,
  };

  @override
  IconData get icon => Icons.checklist;

  @override
  Color get color => AppTheme.primary;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

  @override
  Set<WidgetSize> get supportedSizes => {WidgetSize.medium, WidgetSize.large};

  @override
  @override
  Map<String, dynamic> parseData(WidgetData? data) {
    if (data == null) {
      return {};
    }
    return data.data;
  }


  @override
  Widget buildView(
    BuildContext context,
    Map<String, dynamic> data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    final l10n = context.l10n;
    final tasks = data['tasks'] as List<dynamic>? ?? [];
    final completed = (data['completed'] as num?)?.toInt() ?? 0;
    final total = tasks.length;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.tasksTodayLabel, style: AppTheme.titleMedium),
              Text(
                l10n.tasksCompleted(completed, total),
                style: AppTheme.labelMedium.copyWith(color: AppTheme.primary),
              ),
            ],
          ),
          const SizedBox(height: 4),

          if (total > 0)
            LinearProgressIndicator(
              value: (completed / total).clamp(0.0, 1.0),
              semanticsLabel: context.l10n.progressSemantics(
                (((completed / total).clamp(0.0, 1.0)).clamp(0, 1) * 100).round(),
              ),
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
            ),

          const SizedBox(height: 8),

          // Task list
          if (tasks.isEmpty)
            Center(
              child: Column(
                children: [
                  Icon(Icons.task_alt, size: 48, color: context.colors.onSurfaceVariant),
                  const SizedBox(height: 8),
                  Text(l10n.tasksEmpty, style: AppTheme.bodySmall),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final title = task['title']?.toString() ?? l10n.taskName;
                final priority = task['priority']?.toString() ?? 'normal';
                final isCompleted = task['completed'] == true;
                final time = task['time']?.toString() ?? '';

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        isCompleted
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        size: 16,
                        color: isCompleted ? context.appColors.success : null,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: AppTheme.bodyMedium.copyWith(
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: isCompleted ? null : context.colors.onSurface,
                              ),
                            ),
                            if (time.isNotEmpty)
                              Text(time, style: AppTheme.labelSmall),
                          ],
                        ),
                      ),
                      if (priority == 'high')
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            l10n.highPriority,
                            style: AppTheme.labelSmall.copyWith(
                              color: context.colors.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
