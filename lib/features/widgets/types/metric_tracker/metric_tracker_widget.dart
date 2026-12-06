import 'package:material_ui/material_ui.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/types/metric_tracker/metric_data.dart';

/// Generic metric tracker widget for goal-based metrics
/// (sleep, active minutes, distance, body fat, etc.).
class MetricTrackerWidget extends WidgetDefinition<MetricData> {
  final String _id;
  final String _name;
  final String _description;
  final String _unit;
  final IconData _icon;
  final Color _color;
  final String goalKey;
  final String valueKey;
  final double defaultGoal;

  @override
  final Map<String, dynamic> sampleData;

  MetricTrackerWidget({
    required this._id,
    required this._name,
    required this._description,
    required this._unit,
    required this._icon,
    required this._color,
    this.goalKey = 'goal',
    this.valueKey = 'value',
    this.defaultGoal = 100,
    required this.sampleData,
  });

  @override
  String get id => _id;

  @override
  String get name => _name;

  @override
  String get description => _description;

  @override
  String get category => 'Gesundheit';

  @override
  IconData get icon => _icon;

  @override
  Color get color => _color;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

  @override
  List<WidgetConfigField> get configFields => [
    WidgetConfigField(
      key: goalKey,
      label: 'Ziel ($_unit)',
      description: 'Dein tägliches Ziel',
      type: 'number',
      defaultValue: defaultGoal,
      min: 0,
      max: 10000,
      unit: _unit,
    ),
  ];
  @override
  MetricData parseData(WidgetData? data) =>
      parseTyped(data, _fromJson, const MetricData());

  MetricData _fromJson(Map<String, dynamic> json) => MetricData(
        value: (json[valueKey] as num?)?.toDouble() ?? 0,
        goal: (json[goalKey] as num?)?.toDouble(),
        activities: [
          for (final activity in json['activities'] as List? ?? const [])
            if (activity is Map)
              MetricActivity(
                name: activity['name'] as String?,
                value: (activity[valueKey] as num?)?.toDouble() ?? 0,
                time: activity['time'] as String? ?? '',
              ),
        ],
      );

  @override
  Widget buildView(
    BuildContext context,
    MetricData data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    final l10n = context.l10n;
    final goal = data.goal ?? defaultGoal;
    final value = data.value;
    final remaining = goal - value;
    final progress = (value / goal).clamp(0.0, 1.0);
    final activities = data.activities;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '$value $_unit ${l10n.metricOf} ${goal.toInt()} $_unit',
                  style: AppTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(progress * 100).toInt()}%',
                style: AppTheme.labelMedium.copyWith(color: _color),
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
                          progress >= 1.0 ? context.appColors.success : _color,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('$value', style: AppTheme.titleSmall),
                          Text(_unit, style: AppTheme.labelSmall),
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
                      Text(l10n.metricRemaining(remaining.toInt(), _unit), style: AppTheme.bodyMedium),
                      const SizedBox(height: 4),
                      if (remaining > 0)
                        Text(l10n.metricKeepGoing, style: AppTheme.bodySmall)
                      else
                        Text(
                          l10n.goalReached,
                          style: AppTheme.bodySmall.copyWith(color: context.appColors.success),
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
                final actName = activity.name ?? l10n.activityName;
                final actValue = activity.value;
                final time = activity.time;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(_icon, size: 16, color: context.colors.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(actName, style: AppTheme.bodyMedium),
                            if (time.isNotEmpty)
                              Text(time, style: AppTheme.labelSmall),
                          ],
                        ),
                      ),
                      Text(l10n.metricAdd(actValue.toInt(), _unit), style: AppTheme.labelMedium),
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