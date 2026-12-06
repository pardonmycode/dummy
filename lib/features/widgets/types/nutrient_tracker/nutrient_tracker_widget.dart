import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/models/tracker_base.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/types/nutrient_tracker/nutrient_data.dart';

/// An example entry for today. [time] is `HH:mm`.
typedef SampleMeal = ({String time, String name, num value});

/// Generic nutrient/metric tracker widget that can be configured
/// for any tracker type (protein, carbs, calories, water, etc.).
class NutrientTrackerWidget extends WidgetDefinition<NutrientData> {
  final String nutrient;
  final String unit;
  final String defaultGoalKey;
  final String entryKey;
  final double defaultGoal;
  final List<SampleMeal> sampleMeals;

  NutrientTrackerWidget({
    required this.nutrient,
    required this.unit,
    required this.defaultGoalKey,
    this.entryKey = 'entries',
    this.defaultGoal = 150,
    this.sampleMeals = const [],
  });

  @override
  String get id => '${nutrient}_tracker';

  @override
  String get name => _getNutrientName(nutrient);

  @override
  String get description => 'Tägliche $name-Aufnahme tracken';

  @override
  String get category => 'Gesundheit';

  /// The entries are dated today, because the widget shows today's total.
  @override
  Map<String, dynamic> get sampleData {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return {
      entryKey: [
        for (final meal in sampleMeals)
          {'value': meal.value, 'timestamp': '${today}T${meal.time}:00'},
      ],
      'meals': [
        for (final meal in sampleMeals)
          {'name': meal.name, nutrient: meal.value, 'time': meal.time},
      ],
    };
  }

  @override
  IconData get icon => Icons.fitness_center;

  @override
  Color get color => AppTheme.primary;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

  @override
  List<WidgetConfigField> get configFields => [
    WidgetConfigField(
      key: defaultGoalKey,
      label: 'Tagesziel ($unit)',
      description: 'Dein tägliches $name-Ziel',
      type: 'number',
      defaultValue: defaultGoal,
      min: 0,
      max: 10000,
      unit: unit,
    ),
  ];

  String _getNutrientName(String nutrient) {
    switch (nutrient) {
      case 'protein': return 'Proteine';
      case 'carbs': return 'Kohlenhydrate';
      case 'fat': return 'Fett';
      case 'fiber': return 'Ballaststoffe';
      case 'sugar': return 'Zucker';
      case 'caffeine': return 'Koffein';
      case 'water': return 'Wasser';
      case 'calories': return 'Kalorien';
      default: return nutrient;
    }
  }
  @override
  NutrientData parseData(WidgetData? data) =>
      parseTyped(data, _fromJson, const NutrientData());

  NutrientData _fromJson(Map<String, dynamic> json) => NutrientData(
        entries: _parseEntries(json[entryKey]),
        meals: [
          for (final meal in json['meals'] as List? ?? const [])
            if (meal is Map)
              Meal(
                name: meal['name'] as String?,
                value: (meal[nutrient] as num?)?.toInt() ?? 0,
                time: meal['time'] as String? ?? '',
              ),
        ],
      );

  /// Skips entries without a number or a full timestamp. Converts to local
  /// time, because "today" means the user's day.
  static List<TrackerEntry> _parseEntries(Object? raw) {
    if (raw is! List) return const [];
    final entries = <TrackerEntry>[];
    for (final entry in raw.whereType<Map<dynamic, dynamic>>()) {
      final value = entry['value'];
      final timestamp = DateTime.tryParse('${entry['timestamp']}');
      if (value is num && timestamp != null) {
        entries.add(TrackerEntry(
          value: value,
          timestamp: timestamp.toLocal(),
          note: entry['note'] as String?,
        ));
      }
    }
    return entries;
  }

  @override
  Widget buildView(
    BuildContext context,
    NutrientData data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    final l10n = context.l10n;
    final goalKey = config.get(defaultGoalKey);
    final tracker = TrackerBase(
      target: goalKey ?? defaultGoal,
      unit: unit,
      period: TimePeriod.day,
      entries: data.entries,
    );

    final goal = tracker.target;
    final consumed = tracker.getPeriodTotal();
    final remaining = goal - consumed;
    final progress = tracker.calculateProgress();
    final streak = tracker.calculateStreak();
    final meals = data.meals;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${NumberFormat.decimalPattern().format(consumed)}$unit ${l10n.nutrientOf} ${NumberFormat.decimalPattern().format(goal)}$unit',
                  style: AppTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(progress * 100).toInt()}%',
                style: AppTheme.labelMedium.copyWith(color: AppTheme.primary),
              ),
              if (onQuickAdd != null)
                IconButton(
                  key: Key('add_$id'),
                  icon: const Icon(Icons.add),
                  visualDensity: VisualDensity.compact,
                  tooltip: l10n.addEntryFor(name),
                  onPressed: () async {
                    final value = await showDialog<double>(
                      context: context,
                      builder: (_) => _AddEntryDialog(name: name, unit: unit),
                    );
                    if (value != null) {
                      onQuickAdd(id, {'value': value, 'unit': unit});
                    }
                  },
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
                          progress >= 1.0 ? context.appColors.success : AppTheme.primary,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(NumberFormat.decimalPattern().format(consumed), style: AppTheme.titleSmall),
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
                      Text(l10n.nutrientRemaining(remaining.toInt(), unit), style: AppTheme.bodyMedium),
                      if (streak > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              Icon(Icons.local_fire_department, size: 14, color: context.appColors.warning),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  l10n.nutrientStreak(streak),
                                  style: AppTheme.labelSmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Meal log
          if (meals.isNotEmpty)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: meals.length,
              itemBuilder: (context, index) {
                final meal = meals[index];
                final mealName = meal.name ?? l10n.entryName;
                final mealValue = meal.value;
                final mealTime = meal.time;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.restaurant, size: 16, color: context.colors.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(mealName, style: AppTheme.bodyMedium),
                            if (mealTime.isNotEmpty)
                              Text(mealTime, style: AppTheme.labelSmall),
                          ],
                        ),
                      ),
                      Text(l10n.nutrientMeal(mealValue, unit), style: AppTheme.labelMedium),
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

/// Asks for an amount and returns it, or null if cancelled.
class _AddEntryDialog extends StatefulWidget {
  final String name;
  final String unit;

  const _AddEntryDialog({required this.name, required this.unit});

  @override
  State<_AddEntryDialog> createState() => _AddEntryDialogState();
}

class _AddEntryDialogState extends State<_AddEntryDialog> {
  final _controller = TextEditingController();
  bool _isInvalid = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = double.tryParse(_controller.text.trim().replaceAll(',', '.'));
    if (value == null || !value.isFinite || value <= 0) {
      setState(() => _isInvalid = true);
    } else {
      Navigator.pop(context, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.addEntryFor(widget.name)),
      content: TextField(
        key: const Key('entry_value'),
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          suffixText: widget.unit,
          errorText: _isInvalid ? l10n.invalidNumber : null,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          key: const Key('entry_save'),
          onPressed: _submit,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
