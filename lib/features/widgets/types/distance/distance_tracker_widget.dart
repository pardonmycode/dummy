import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/types/distance/distance_data.dart';

/// Distance tracker widget - shows daily distance walked/run.
class DistanceTrackerWidget extends WidgetDefinition<DistanceData> {
  @override
  String get id => 'distance_tracker';

  @override
  String get name => 'Distanz';

  @override
  String get description => 'Tägliche Distanz tracken';

  @override
  String get category => 'Gesundheit';

  @override
  Map<String, dynamic> get sampleData => const {
    'goal': 10000,
    'distance': 6500,
    'activities': [
      {'name': 'Laufen', 'distance': 3000, 'time': '07:30'},
      {'name': 'Zu Fuß gehen', 'distance': 2000, 'time': '12:00'},
      {'name': 'Radfahren', 'distance': 1500, 'time': '17:00'},
    ],
  };

  @override
  IconData get icon => Icons.directions_run;

  @override
  Color get color => Colors.blue;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

  @override
  DistanceData parseData(WidgetData? data) =>
      parseTyped(data, DistanceData.fromJson, const DistanceData());


  @override
  Widget buildView(
    BuildContext context,
    DistanceData data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    final l10n = context.l10n;
    final goal = data.goal;
    final distance = data.distance;
    final remaining = goal - distance;
    final progress = distance / goal;
    final activities = data.activities;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            // Wraps instead of overflowing with a large system font
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                '${distance ~/ 1000}${l10n.distanceKm} ${l10n.proteinOf} ${goal ~/ 1000}${l10n.distanceKm}',
                style: AppTheme.titleMedium,
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: AppTheme.labelMedium.copyWith(color: Colors.blue),
              ),
            ],
          ),
          const SizedBox(height: 8),

          AspectRatio(
            aspectRatio: 1.5,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        semanticsLabel: context.l10n.progressSemantics(
                          ((progress).clamp(0, 1) * 100).round(),
                        ),
                        strokeWidth: 8,
                        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          progress >= 1.0 ? context.appColors.success : Colors.blue,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${distance ~/ 1000}',
                            style: AppTheme.titleSmall,
                          ),
                          Text(l10n.distanceKm, style: AppTheme.labelSmall),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.metricRemaining(remaining ~/ 1000, l10n.distanceKm),
                        style: AppTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      if (remaining > 0)
                        Text(l10n.distanceKeepGoing, style: AppTheme.bodySmall)
                      else
                        Text(
                          l10n.goalReached,
                          style: AppTheme.bodySmall.copyWith(
                            color: context.appColors.success,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          if (activities.isNotEmpty)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activities.length,
              itemBuilder: (context, index) {
                final activity = activities[index];
                final name = activity.name ?? l10n.activityName;
                final dist = activity.distance;
                final time = activity.time;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.directions_run, size: 16, color: context.colors.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: AppTheme.bodyMedium),
                            if (time.isNotEmpty)
                              Text(time, style: AppTheme.labelSmall),
                          ],
                        ),
                      ),
                      Text('${dist ~/ 1000}${l10n.distanceKm}', style: AppTheme.labelMedium),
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
