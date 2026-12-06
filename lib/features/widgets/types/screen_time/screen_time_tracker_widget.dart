import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';

/// Screen time tracker widget - shows daily screen time by app.
class ScreenTimeTrackerWidget extends WidgetDefinition<Map<String, dynamic>> {
  @override
  String get id => 'screen_time_tracker';

  @override
  String get name => 'Bildschirmzeit';

  @override
  String get description => 'Tägliche Bildschirmzeit tracken';

  @override
  String get category => 'Gesundheit';

  @override
  Map<String, dynamic> get sampleData => const {
    'total': 315,
    'goal': 480,
    'apps': [
      {'name': 'WhatsApp', 'minutes': 45},
      {'name': 'Instagram', 'minutes': 90},
      {'name': 'YouTube', 'minutes': 120},
      {'name': 'Browser', 'minutes': 60},
    ],
  };

  @override
  IconData get icon => Icons.screen_lock_portrait;

  @override
  Color get color => AppTheme.primary;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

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
    final totalMinutes = (data['total'] as num?)?.toInt() ?? 0;
    final goalMinutes = (data['goal'] as num?)?.toInt() ?? 480;
    final apps = data['apps'] as List<dynamic>? ?? [];

    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    final goalHours = goalMinutes ~/ 60;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$hours${l10n.screenTimeHours} $minutes${l10n.screenTimeMinutes}', style: AppTheme.titleMedium),
              Text(l10n.screenTimeGoal(goalHours), style: AppTheme.labelSmall),
            ],
          ),
          const SizedBox(height: 8),

          LinearProgressIndicator(
            value: (totalMinutes / goalMinutes).clamp(0.0, 1.0),
            semanticsLabel: context.l10n.progressSemantics(
              (((totalMinutes / goalMinutes).clamp(0.0, 1.0)).clamp(0, 1) * 100).round(),
            ),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
          ),
          const SizedBox(height: 12),

          // Top apps
          if (apps.isNotEmpty)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: apps.length,
              itemBuilder: (context, index) {
                final app = apps[index];
                final name = app['name']?.toString() ?? l10n.screenTimeApp;
                final appMinutes = (app['minutes'] as num?)?.toInt() ?? 0;
                final appHours = appMinutes ~/ 60;
                final appMins = appMinutes % 60;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.apps, size: 16, color: context.colors.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Expanded(child: Text(name, style: AppTheme.bodyMedium)),
                      Text(
                        appHours > 0
                            ? '$appHours${l10n.screenTimeHours} $appMins${l10n.screenTimeMinutes}'
                            : '$appMins${l10n.screenTimeMinutes}',
                        style: AppTheme.bodySmall,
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
