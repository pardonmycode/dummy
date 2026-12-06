import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/types/steps/steps_data.dart';

/// Steps tracker widget using typed StepsData model.
class StepsTrackerWidget extends WidgetDefinition<StepsData> {
  @override
  String get id => 'steps_tracker';

  @override
  String get name => 'Schritte';

  @override
  String get description => 'Tägliche Schritte tracken';

  @override
  String get category => 'Gesundheit';

  @override
  Map<String, dynamic> get sampleData => const {
    'goal': 10000,
    'steps': 6847,
    'distanceKm': 4.8,
    'calories': 312,
  };

  @override
  IconData get icon => Icons.directions_walk;

  @override
  Color get color => AppTheme.success;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

  /// Parse raw data into typed StepsData model.
  @override
  StepsData parseData(WidgetData? data) {
    if (data == null) {
      return StepsData.fromJson({});
    }
    try {
      return StepsData(
        steps: (data.data['steps'] as num?) ?? 0,
        goal: (data.data['goal'] as num?) ?? 10000,
        distanceKm: (data.data['distanceKm'] as num?) ?? 0,
        calories: (data.data['calories'] as num?) ?? 0,
        streak: (data.data['streak'] as int?) ?? 0,
      );
    } catch (e) {
      // Fallback to fromJson
      return StepsData.fromJson(data.data);
    }
  }

  @override
  Widget buildView(

      BuildContext context,

      StepsData data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    final l10n = context.l10n;
    final steps = data.steps;
    final goal = data.goal;
    final distance = data.distanceKm;
    final calories = data.calories;
    final streak = data.streak;

    final progress = goal > 0 ? (steps / goal).clamp(0.0, 1.0) : 0.0;

    // Ring and stats side by side, so the widget fits a 1-cell-high tile
    // even with the source line below it.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$steps ${l10n.stepsLabel}',
                style: AppTheme.titleMedium,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const Icon(Icons.directions_walk, color: AppTheme.success),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            // Progress ring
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
                      progress >= 1.0 ? context.appColors.success : AppTheme.success,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: AppTheme.titleSmall,
                      ),
                      Text(l10n.stepsGoalLabel, style: AppTheme.labelSmall),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (streak > 0)
                    Row(
                      children: [
                        Icon(Icons.local_fire_department, size: 16, color: context.appColors.warning),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            l10n.stepsStreak(streak),
                            style: AppTheme.labelMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  _stat('${distance.toStringAsFixed(1)} ${l10n.distanceKm}', l10n.stepsDistanceLabel),
                  _stat('${calories.toInt()} ${l10n.caloriesUnit}', l10n.stepsCaloriesLabel),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _stat(String value, String label) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: value, style: AppTheme.bodyMedium),
          TextSpan(text: '  $label', style: AppTheme.labelSmall),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
