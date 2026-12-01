import 'package:flutter_test/flutter_test.dart';
import 'package:widgetly/features/widgets/framework/widget_type_ids.dart';
import 'package:widgetly/features/widgets/ui/types/nutrient_tracker/nutrient_tracker_widget.dart';

void main() {
  group('NutrientTrackerWidget', () {
    test('can be instantiated with different nutrients', () {
      final protein = NutrientTrackerWidget(
        nutrient: Nutrients.protein,
        unit: 'g',
        defaultGoalKey: 'goal',
      );
      expect(protein, isNotNull);
      expect(protein.id, WidgetTypeIds.proteinTracker);

      final carbs = NutrientTrackerWidget(
        nutrient: Nutrients.carbs,
        unit: 'g',
        defaultGoalKey: 'goal',
      );
      expect(carbs, isNotNull);
      expect(carbs.id, WidgetTypeIds.carbsTracker);

      final calories = NutrientTrackerWidget(
        nutrient: Nutrients.calories,
        unit: 'kcal',
        defaultGoalKey: 'goal',
        defaultGoal: 2000,
      );
      expect(calories, isNotNull);
      expect(calories.id, WidgetTypeIds.caloriesTracker);
    });
  });
}