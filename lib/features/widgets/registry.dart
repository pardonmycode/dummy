import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetly/features/widgets/framework/widget_registry.dart';
import 'package:widgetly/features/widgets/framework/widget_type_ids.dart';
import 'package:widgetly/features/widgets/ui/types/weather/weather_widget.dart';
import 'package:widgetly/features/widgets/ui/types/parties/parties_widget.dart';
import 'package:widgetly/features/widgets/ui/types/steps/steps_tracker_widget.dart';
import 'package:widgetly/features/widgets/ui/types/sleep/sleep_tracker_widget.dart';
import 'package:widgetly/features/widgets/ui/types/weight/weight_tracker_widget.dart';
import 'package:widgetly/features/widgets/ui/types/briefing/tagesbriefing_widget.dart';
import 'package:widgetly/features/widgets/ui/types/body_fat/body_fat_tracker_widget.dart';
import 'package:widgetly/features/widgets/ui/types/heart_rate/heart_rate_tracker_widget.dart';
import 'package:widgetly/features/widgets/ui/types/mood/mood_tracker_widget.dart';
import 'package:widgetly/features/widgets/ui/types/tasks/tasks_widget.dart';
import 'package:widgetly/features/widgets/ui/types/stress/stress_tracker_widget.dart';
import 'package:widgetly/features/widgets/ui/types/screen_time/screen_time_tracker_widget.dart';
import 'package:widgetly/features/widgets/ui/types/medications/medications_tracker_widget.dart';
import 'package:widgetly/features/widgets/ui/types/calendar/calendar_widget.dart';
import 'package:widgetly/features/widgets/ui/types/quick_notes/quick_notes_widget.dart';
import 'package:widgetly/features/widgets/ui/types/distance/distance_tracker_widget.dart';
import 'package:widgetly/features/widgets/ui/types/custom/custom_tracker_widget.dart';
import 'package:widgetly/features/widgets/ui/types/nutrient_tracker/nutrient_tracker_widget.dart';
import 'package:widgetly/features/widgets/ui/types/metric_tracker/metric_tracker_widget.dart';

/// The one list of all widget types. The dashboard, the "add widget" sheet and
/// the catalog page all read it. To add a widget type, register it here.
final widgetRegistryProvider = Provider<WidgetRegistry>((ref) {
  return WidgetRegistry()
    ..register(WeatherWidget())
    ..register(PartiesWidget())
    ..register(StepsTrackerWidget())
    ..register(SleepTrackerWidget())
    ..register(WeightTrackerWidget())
    ..register(TagesbriefingWidget())
    ..register(BodyFatTrackerWidget())
    ..register(HeartRateTrackerWidget())
    ..register(MoodTrackerWidget())
    ..register(TasksWidget())
    ..register(StressTrackerWidget())
    ..register(ScreenTimeTrackerWidget())
    ..register(MedicationsTrackerWidget())
    ..register(CalendarWidget())
    ..register(QuickNotesWidget())
    ..register(DistanceTrackerWidget())
    ..register(CustomTrackerWidget())
    ..register(MetricTrackerWidget(
      id: WidgetTypeIds.activeMinutesTracker,
      name: 'Aktive Minuten',
      description: 'Tägliche aktive Minuten tracken',
      unit: 'min',
      icon: Icons.sports_score,
      color: Colors.teal,
      goalKey: 'goal',
      valueKey: 'minutes',
      defaultGoal: 60,
    ))
    ..register(NutrientTrackerWidget(nutrient: Nutrients.protein, unit: 'g', defaultGoalKey: 'goal', defaultGoal: 150))
    ..register(NutrientTrackerWidget(nutrient: Nutrients.carbs, unit: 'g', defaultGoalKey: 'goal', defaultGoal: 250))
    ..register(NutrientTrackerWidget(nutrient: Nutrients.fat, unit: 'g', defaultGoalKey: 'goal', defaultGoal: 70))
    ..register(NutrientTrackerWidget(nutrient: Nutrients.calories, unit: 'kcal', defaultGoalKey: 'goal', defaultGoal: 2000))
    ..register(NutrientTrackerWidget(nutrient: Nutrients.fiber, unit: 'g', defaultGoalKey: 'goal', defaultGoal: 30))
    ..register(NutrientTrackerWidget(nutrient: Nutrients.sugar, unit: 'g', defaultGoalKey: 'goal', defaultGoal: 50))
    ..register(NutrientTrackerWidget(nutrient: Nutrients.caffeine, unit: 'mg', defaultGoalKey: 'goal', defaultGoal: 400))
    ..register(NutrientTrackerWidget(nutrient: Nutrients.water, unit: 'ml', defaultGoalKey: 'goal', defaultGoal: 2000));
});
