import 'package:flutter/foundation.dart';

import 'package:widgetly/core/models/tracker_base.dart';

/// Data of a nutrient tracker: the entries (for today's total) and the
/// meals they came from. The JSON keys depend on the nutrient, so the
/// widget parses it.
@immutable
class NutrientData {
  const NutrientData({this.entries = const [], this.meals = const []});

  final List<TrackerEntry> entries;
  final List<Meal> meals;
}

/// One meal and how much of the nutrient it had.
@immutable
class Meal {
  const Meal({this.name, this.value = 0, this.time = ''});

  final String? name;
  final int value;
  final String time;
}
