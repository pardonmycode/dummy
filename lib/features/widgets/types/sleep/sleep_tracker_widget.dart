import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';

/// Sleep tracker widget - shows sleep duration and quality.
class SleepTrackerWidget extends WidgetDefinition<Map<String, dynamic>> {
  @override
  String get id => 'sleep_tracker';

  @override
  String get name => 'Schlaf';

  @override
  String get description => 'Schlafdauer und -qualität tracken';

  @override
  String get category => 'Gesundheit';

  @override
  Map<String, dynamic> get sampleData => const {'goal': 8, 'slept': 7.5, 'quality': 8};

  @override
  IconData get icon => Icons.bedtime;

  @override
  Color get color => AppTheme.accent;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

  @override
  List<WidgetConfigField> get configFields => [
    const WidgetConfigField(
      key: 'goal',
      label: 'Schlafziel (h)',
      description: 'Dein tägliches Schlafziel in Stunden',
      type: 'number',
      defaultValue: 8,
      min: 4,
      max: 12,
      unit: 'h',
    ),
  ];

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
    final goal = (data['goal'] as num?)?.toInt() ?? 8;
    final slept = (data['slept'] as num?)?.toDouble() ?? 0.0;
    final quality = (data['quality'] as num?)?.toInt() ?? 0;
    final progress = slept / goal;
    final remaining = (goal - slept).round();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$slept${l10n.sleepHours} ${l10n.sleepOf} $goal${l10n.sleepHours}', style: AppTheme.titleMedium),
              Text(
                '${(progress * 100).toInt()}%',
                style: AppTheme.labelMedium.copyWith(color: AppTheme.accent),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Progress ring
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
                          progress >= 1.0 ? context.appColors.success : AppTheme.accent,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${slept.toInt()}', style: AppTheme.titleSmall),
                          Text(l10n.sleepHours, style: AppTheme.labelSmall),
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
                      Text(l10n.sleepRemaining(remaining), style: AppTheme.bodyMedium),
                      const SizedBox(height: 4),
                      if (quality > 0)
                        Text(
                          '${l10n.qualityLabel}: $quality/10',
                          style: AppTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Sleep score
          if (quality > 0)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: Row(
                children: [
                  const Icon(Icons.nights_stay, size: 16, color: AppTheme.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      quality >= 7
                          ? l10n.sleepQualityGood
                          : l10n.sleepQualityImprove,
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
