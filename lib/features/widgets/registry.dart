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
import 'package:widgetly/features/widgets/ui/types/nutrient_tracker/nutrient_trackers.dart';
import 'package:widgetly/features/widgets/ui/types/metric_tracker/metric_tracker_widget.dart';

/// The one list of all widget types. The dashboard, the "add widget" sheet and
/// the catalog page all read it. To add a widget type, register it here.
final widgetRegistryProvider = Provider<WidgetRegistry>((ref) {
  final registry = WidgetRegistry()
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
      sampleData: const {
        'goal': 60,
        'minutes': 35,
        'activities': [
          {'name': 'Laufen', 'minutes': 20, 'time': '07:30'},
          {'name': 'Treppensteigen', 'minutes': 5, 'time': '09:00'},
          {'name': 'Radfahren', 'minutes': 10, 'time': '17:00'},
        ],
      },
    ));

  nutrientTrackers.forEach(registry.register);
  return registry;
});
