import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/types/weight/weight_data.dart';
import 'package:widgetly/features/widgets/core/goal_trend.dart';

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
    final trend = Trend.parse(data.trend);
    final lastChange = data.lastChange;

    final diff = (current - goal).abs();
    final progress = goalProgress(start: start, current: current, goal: goal);
    final reached = goalReached(start: start, current: current, goal: goal);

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
            value: progress,
            semanticsLabel: context.l10n.progressSemantics((progress * 100).round()),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
          ),
          const SizedBox(height: 4),

          // Diff text
          Text(
            reached
                ? l10n.goalReached
                : current > goal
                    ? l10n.weightToGoal(diff.toStringAsFixed(1))
                    : l10n.weightToGain(diff.toStringAsFixed(1)),
            style: AppTheme.bodySmall,
          ),
          const SizedBox(height: 8),

          TrendBanner(
            trend: trend,
            text: _trendText(l10n, trend),
            detail: lastChange,
            // Losing weight is good when the goal is below the start
            fallingIsGood: goal <= start,
          ),
        ],
      ),
    );
  }

  String _trendText(AppLocalizations l10n, Trend trend) => switch (trend) {
        Trend.falling => l10n.weightLoss,
        Trend.rising => l10n.weightGain,
        Trend.stable => l10n.weightStable,
      };
}
