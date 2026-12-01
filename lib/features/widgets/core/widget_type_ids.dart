/// Centralized widget type ID constants.
///
/// All widget types must use these constants instead of magic strings
/// to prevent typos and ensure consistency across the codebase.
library;

/// Nutrient type constants used with NutrientTrackerWidget.
class Nutrients {
  Nutrients._();

  static const String protein = 'protein';
  static const String carbs = 'carbs';
  static const String fat = 'fat';
  static const String calories = 'calories';
  static const String fiber = 'fiber';
  static const String sugar = 'sugar';
  static const String caffeine = 'caffeine';
  static const String water = 'water';
}

class WidgetTypeIds {
  WidgetTypeIds._();

  // Weather
  static const String weather = 'weather';

  // Health & Fitness
  static const String stepsTracker = 'steps_tracker';
  static const String sleepTracker = 'sleep_tracker';
  static const String weightTracker = 'weight_tracker';
  static const String bodyFatTracker = 'body_fat_tracker';
  static const String heartRateTracker = 'heart_rate_tracker';
  static const String activeMinutesTracker = 'active_minutes_tracker';
  static const String distanceTracker = 'distance_tracker';

  // Nutrition widget type IDs (derived from nutrient names)
  static const String proteinTracker = 'protein_tracker';
  static const String carbsTracker = 'carbs_tracker';
  static const String fatTracker = 'fat_tracker';
  static const String caloriesTracker = 'calories_tracker';
  static const String fiberTracker = 'fiber_tracker';
  static const String sugarTracker = 'sugar_tracker';
  static const String caffeineTracker = 'caffeine_tracker';
  static const String waterTracker = 'water_tracker';

  // Productivity
  static const String tasks = 'tasks';
  static const String calendar = 'calendar';
  static const String quickNotes = 'quick_notes';

  // Lifestyle
  static const String parties = 'parties';
  static const String moodTracker = 'mood_tracker';
  static const String stressTracker = 'stress_tracker';
  static const String screenTimeTracker = 'screen_time_tracker';
  static const String medicationsTracker = 'medications_tracker';

  static const String briefing = 'tagesbriefing';

  static const String customTracker = 'custom_tracker';

  /// Every widget type. A test checks that it matches the registry.
  static const List<String> all = [
    weather,
    stepsTracker,
    sleepTracker,
    weightTracker,
    bodyFatTracker,
    heartRateTracker,
    activeMinutesTracker,
    distanceTracker,
    proteinTracker,
    carbsTracker,
    fatTracker,
    caloriesTracker,
    fiberTracker,
    sugarTracker,
    caffeineTracker,
    waterTracker,
    tasks,
    calendar,
    quickNotes,
    parties,
    moodTracker,
    stressTracker,
    screenTimeTracker,
    medicationsTracker,
    briefing,
    customTracker,
  ];
}
