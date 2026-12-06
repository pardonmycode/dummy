import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/types/heart_rate/heart_rate_data.dart';

/// Heart rate tracker widget - shows current and resting heart rate.
class HeartRateTrackerWidget extends WidgetDefinition<HeartRateData> {
  @override
  String get id => 'heart_rate_tracker';

  @override
  String get name => 'Puls';

  @override
  String get description => 'Puls und Ruhepuls tracken';

  @override
  String get category => 'Gesundheit';

  @override
  Map<String, dynamic> get sampleData => const {'current': 72, 'resting': 62, 'max': 145, 'trend': 'down'};

  @override
  IconData get icon => Icons.favorite;

  @override
  Color get color => Colors.red;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

  @override
  HeartRateData parseData(WidgetData? data) =>
      parseTyped(data, HeartRateData.fromJson, const HeartRateData());


  @override
  Widget buildView(
    BuildContext context,
    HeartRateData data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    final l10n = context.l10n;
    final current = data.current;
    final resting = data.resting;
    final max = data.max;
    final trend = data.trend;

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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.heartRateCurrent, style: AppTheme.labelSmall),
                  Text('$current ${l10n.heartRateBpm}', style: AppTheme.titleMedium),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(l10n.heartRateResting, style: AppTheme.labelSmall),
                  Text('$resting ${l10n.heartRateBpm}', style: AppTheme.titleSmall),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (max > 0)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(l10n.heartRateMax, style: AppTheme.bodySmall),
                  ),
                  Text('$max ${l10n.heartRateBpm}', style: AppTheme.bodyMedium),
                ],
              ),
            ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Row(
              children: [
                const Icon(Icons.heart_broken, size: 16, color: Colors.red),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trend == 'down'
                        ? l10n.heartRateImproving
                        : l10n.heartRateStable,
                    style: AppTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
