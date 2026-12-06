import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/types/custom/custom_tracker_data.dart';

/// Custom tracker widget - user can define name, unit, and goal.
class CustomTrackerWidget extends WidgetDefinition<CustomTrackerData> {
  @override
  String get id => 'custom_tracker';

  @override
  String get name => 'Eigener Tracker';

  @override
  String get description =>
      'Eigenen Tracker mit Name, Einheit und Ziel erstellen';

  @override
  String get category => 'Gesundheit';

  @override
  Map<String, dynamic> get sampleData => const {
    'name': 'Leseminuten',
    'unit': 'min',
    'goal': 60,
    'current': 35,
    'entries': [
      {'name': 'Buch: Dune', 'amount': 20, 'time': '20:00'},
      {'name': 'Zeitung lesen', 'amount': 15, 'time': '08:00'},
    ],
  };

  @override
  IconData get icon => Icons.create_new_folder;

  @override
  Color get color => Colors.purple;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

  @override
  CustomTrackerData parseData(WidgetData? data) =>
      parseTyped(data, CustomTrackerData.fromJson, const CustomTrackerData());


  @override
  Widget buildView(
    BuildContext context,
    CustomTrackerData data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    final l10n = context.l10n;
    final trackerName = data.name ?? l10n.myTracker;
    final unit = data.unit ?? l10n.units;
    final goal = data.goal;
    final current = data.current;
    final remaining = goal - current;
    final progress = current / goal;
    final entries = data.entries;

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
              Text(trackerName, style: AppTheme.titleMedium),
              Text(
                '${(progress * 100).toInt()}%',
                style: AppTheme.labelMedium.copyWith(color: Colors.purple),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            // Wraps instead of overflowing with a large system font
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(l10n.customCurrent(current, unit), style: AppTheme.bodySmall),
              Text(l10n.customOf(goal, unit), style: AppTheme.bodySmall),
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
                          progress >= 1.0 ? context.appColors.success : Colors.purple,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('$current', style: AppTheme.titleSmall),
                          Text(unit, style: AppTheme.labelSmall),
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
                      Text(l10n.customRemaining(remaining, unit), style: AppTheme.bodyMedium),
                      const SizedBox(height: 4),
                      if (remaining > 0)
                        Text(l10n.customKeepGoing, style: AppTheme.bodySmall)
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

          if (entries.isNotEmpty)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                final name = entry.name ?? l10n.entryName;
                final amount = entry.amount;
                final time = entry.time;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.add_circle, size: 16, color: context.colors.onSurfaceVariant),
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
                      Text(l10n.customAdd(amount), style: AppTheme.labelMedium),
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
