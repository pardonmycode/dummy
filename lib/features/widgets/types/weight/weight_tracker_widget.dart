import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/types/weight/weight_data.dart';

/// Weight tracker widget - shows current weight, goal, and progress.
class WeightTrackerWidget extends WidgetDefinition<WeightData> {
  @override
  String get id => 'weight_tracker';

  @override
  String get name => 'Gewicht';

  @override
  String get description => 'Gewichtsverlauf und Ziel tracken';

  @override
  String get category => 'Gesundheit';

  @override
  Map<String, dynamic> get sampleData => const {
    'current': 82.5,
    'goal': 75.0,
    'start': 85.0,
    'trend': 'down',
    'lastChange': '-0.5 kg letzte Woche',
  };

  @override
  IconData get icon => Icons.scale;

  @override
  Color get color => AppTheme.primary;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

  @override
  WeightData parseData(WidgetData? data) =>
      parseTyped(data, WeightData.fromJson, const WeightData());


  @override
  Widget buildView(
    BuildContext context,
    WeightData data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    final l10n = context.l10n;
    final current = data.current;
    final goal = data.goal;
    final start = data.start ?? current;
    final trend = data.trend;
    final lastChange = data.lastChange;

    final diff = current - goal;
    final progress = (start - goal) != 0
        ? (current - start) / (start - goal)
        : 0;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Current weight display
          Wrap(
            // Wraps instead of overflowing with a large system font
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.weightCurrent, style: AppTheme.labelSmall),
                  Text(
                    '${current.toStringAsFixed(1)} kg',
                    style: AppTheme.titleMedium,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(l10n.weightGoal, style: AppTheme.labelSmall),
                  Text(
                    '${goal.toStringAsFixed(1)} kg',
                    style: AppTheme.titleSmall,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Progress bar
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0).toDouble(),
            semanticsLabel: context.l10n.progressSemantics(
              ((progress.clamp(0.0, 1.0).toDouble()).clamp(0, 1) * 100).round(),
            ),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
          ),
          const SizedBox(height: 4),

          // Diff text
          Text(
            diff > 0
                ? l10n.weightToGoal(diff.toStringAsFixed(1))
                : l10n.goalReached,
            style: AppTheme.bodySmall,
          ),
          const SizedBox(height: 8),

          // Trend indicator
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _trendColor(context, trend).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Row(
              children: [
                Icon(_trendIcon(trend), size: 16, color: _trendColor(context, trend)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_trendText(l10n, trend), style: AppTheme.bodyMedium),
                      if (lastChange.isNotEmpty)
                        Text(lastChange, style: AppTheme.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _trendColor(BuildContext context, String trend) {
    switch (trend) {
      case 'down':
        return context.appColors.success;
      case 'up':
        return context.appColors.warning;
      default:
        return context.colors.onSurfaceVariant;
    }
  }

  IconData _trendIcon(String trend) {
    switch (trend) {
      case 'down':
        return Icons.trending_down;
      case 'up':
        return Icons.trending_up;
      default:
        return Icons.remove;
    }
  }

  String _trendText(AppLocalizations l10n, String trend) {
    switch (trend) {
      case 'down':
        return l10n.weightLoss;
      case 'up':
        return l10n.weightGain;
      default:
        return l10n.weightStable;
    }
  }
}
