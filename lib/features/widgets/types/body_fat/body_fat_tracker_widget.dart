import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/types/body_fat/body_fat_data.dart';

/// Body fat tracker widget - shows body fat percentage and progress.
class BodyFatTrackerWidget extends WidgetDefinition<BodyFatData> {
  @override
  String get id => 'body_fat_tracker';

  @override
  String get name => 'Körperfett';

  @override
  String get description => 'Körperfettprozentsatz tracken';

  @override
  String get category => 'Gesundheit';

  @override
  Map<String, dynamic> get sampleData => const {'current': 22.5, 'goal': 18.0, 'start': 25.0, 'trend': 'down'};

  @override
  IconData get icon => Icons.fitness_center;

  @override
  Color get color => AppTheme.accent;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

  @override
  BodyFatData parseData(WidgetData? data) =>
      parseTyped(data, BodyFatData.fromJson, const BodyFatData());


  @override
  Widget buildView(
    BuildContext context,
    BodyFatData data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    final l10n = context.l10n;
    final current = data.current;
    final goal = data.goal;
    final start = data.start ?? current;
    final trend = data.trend;

    final progress = (start - goal) != 0
        ? (current - start) / (start - goal)
        : 0;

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
                '${current.toStringAsFixed(1)}%',
                style: AppTheme.titleMedium,
              ),
              Text(
                '${l10n.weightGoal}: ${goal.toStringAsFixed(1)}%',
                style: AppTheme.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: 8),

          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0).toDouble(),
            semanticsLabel: context.l10n.progressSemantics(
              ((progress.clamp(0.0, 1.0).toDouble()).clamp(0, 1) * 100).round(),
            ),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accent),
          ),
          const SizedBox(height: 4),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Row(
              children: [
                Icon(
                  trend == 'down' ? Icons.trending_down : Icons.remove,
                  size: 16,
                  color: AppTheme.accent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trend == 'down'
                        ? '${l10n.bodyFatLabel} ${l10n.takingOff}'
                        : '${l10n.bodyFatLabel} ${l10n.stableLabel}',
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
