import 'package:widgetly/features/widgets/framework/widget_type_ids.dart';
import 'package:widgetly/features/widgets/ui/types/nutrient_tracker/nutrient_tracker_widget.dart';

/// All nutrient trackers. Each one is a configured [NutrientTrackerWidget].
final nutrientTrackers = [
  NutrientTrackerWidget(
    nutrient: Nutrients.protein,
    unit: 'g',
    defaultGoalKey: 'goal',
    defaultGoal: 150,
    sampleMeals: const [
      (time: '08:00', name: 'Frühstück: Eier & Avocado', value: 25),
      (time: '12:30', name: 'Mittag: Hähnchen & Reis', value: 40),
      (time: '15:00', name: 'Snack: Protein Shake', value: 30),
    ],
  ),
  NutrientTrackerWidget(
    nutrient: Nutrients.carbs,
    unit: 'g',
    defaultGoalKey: 'goal',
    defaultGoal: 250,
    sampleMeals: const [
      (time: '08:00', name: 'Frühstück: Porridge', value: 45),
      (time: '12:30', name: 'Mittag: Reis & Gemüse', value: 75),
      (time: '15:00', name: 'Snack: Obst', value: 25),
    ],
  ),
  NutrientTrackerWidget(
    nutrient: Nutrients.fat,
    unit: 'g',
    defaultGoalKey: 'goal',
    defaultGoal: 70,
    sampleMeals: const [
      (time: '08:00', name: 'Frühstück: Eier & Avocado', value: 15),
      (time: '12:30', name: 'Mittag: Hähnchen & Reis', value: 18),
      (time: '15:00', name: 'Snack: Nüsse', value: 12),
    ],
  ),
  NutrientTrackerWidget(
    nutrient: Nutrients.calories,
    unit: 'kcal',
    defaultGoalKey: 'goal',
    defaultGoal: 2000,
    sampleMeals: const [
      (time: '08:00', name: 'Frühstück: Porridge', value: 350),
      (time: '12:30', name: 'Mittag: Hähnchen & Reis', value: 500),
      (time: '15:00', name: 'Snack: Apfel & Nüsse', value: 200),
    ],
  ),
  NutrientTrackerWidget(
    nutrient: Nutrients.fiber,
    unit: 'g',
    defaultGoalKey: 'goal',
    defaultGoal: 30,
    sampleMeals: const [
      (time: '08:00', name: 'Frühstück: Haferflocken', value: 6),
      (time: '12:30', name: 'Mittag: Salat mit Vollkornbrot', value: 8),
      (time: '15:00', name: 'Snack: Beeren', value: 4),
    ],
  ),
  NutrientTrackerWidget(
    nutrient: Nutrients.sugar,
    unit: 'g',
    defaultGoalKey: 'goal',
    defaultGoal: 50,
    sampleMeals: const [
      (time: '08:00', name: 'Frühstück: Joghurt mit Honig', value: 15),
      (time: '15:00', name: 'Snack: Schokoriegel', value: 12),
      (time: '17:00', name: 'Getränk: Saft', value: 5),
    ],
  ),
  NutrientTrackerWidget(
    nutrient: Nutrients.caffeine,
    unit: 'mg',
    defaultGoalKey: 'goal',
    defaultGoal: 400,
    sampleMeals: const [
      (time: '08:00', name: 'Kaffee', value: 100),
      (time: '11:00', name: 'Tee', value: 50),
      (time: '14:00', name: 'Energy Drink', value: 100),
    ],
  ),
  NutrientTrackerWidget(
    nutrient: Nutrients.water,
    unit: 'ml',
    defaultGoalKey: 'goal',
    defaultGoal: 2000,
    sampleMeals: const [
      (time: '08:00', name: 'Wasser', value: 250),
      (time: '12:30', name: 'Wasser', value: 500),
      (time: '15:00', name: 'Tee', value: 250),
      (time: '17:30', name: 'Wasser', value: 250),
    ],
  ),
];
