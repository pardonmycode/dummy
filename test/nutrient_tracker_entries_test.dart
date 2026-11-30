import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetly/features/widgets/framework/widget_data.dart';
import 'package:widgetly/features/widgets/framework/widget_definition.dart';
import 'package:widgetly/features/widgets/ui/types/nutrient_tracker/nutrient_tracker_widget.dart';

import 'test_helpers.dart';

void main() {
  final definition = NutrientTrackerWidget(
    nutrient: 'protein',
    unit: 'g',
    defaultGoalKey: 'goal',
  );

  Future<void> pumpTracker(
    WidgetTester tester,
    List<Map<String, dynamic>> entries, {
    void Function(String, Map<String, dynamic>)? onQuickAdd,
  }) =>
      pumpApp(
        tester,
        Builder(
          builder: (context) => definition.buildViewFromData(
            context,
            WidgetData(data: {'entries': entries}, generatedAt: DateTime.now()),
            WidgetDataState.ready,
            const WidgetConfig(),
            onQuickAdd: onQuickAdd,
          ),
        ),
      );

  testWidgets('adds up today\'s entries and skips invalid ones',
      (tester) async {
    final now = DateTime.now().toUtc();
    await pumpTracker(tester, [
      {'value': 20.0, 'timestamp': now.toIso8601String()},
      {'value': 15, 'timestamp': now.toIso8601String()},
      {
        'value': 99,
        'timestamp': now.subtract(const Duration(days: 2)).toIso8601String(),
      },
      {'value': 99, 'timestamp': '08:00'},
      {'value': 'x', 'timestamp': now.toIso8601String()},
    ]);

    expect(find.text('35g of 150g'), findsOneWidget);
    expect(find.byKey(const Key('add_protein_tracker')), findsNothing);
  });

  testWidgets('only accepts positive amounts, also with a comma',
      (tester) async {
    final added = <Map<String, dynamic>>[];
    await pumpTracker(tester, [], onQuickAdd: (_, entry) => added.add(entry));

    await tester.tap(find.byKey(const Key('add_protein_tracker')));
    await tester.pumpAndSettle();
    for (final invalid in ['', 'abc', '-5', '0']) {
      await tester.enterText(find.byKey(const Key('entry_value')), invalid);
      await tester.tap(find.byKey(const Key('entry_save')));
      await tester.pumpAndSettle();
      expect(find.text('Invalid number'), findsOneWidget);
    }
    await tester.enterText(find.byKey(const Key('entry_value')), '12,5');
    await tester.tap(find.byKey(const Key('entry_save')));
    await tester.pumpAndSettle();

    expect(added, [
      {'value': 12.5, 'unit': 'g'},
    ]);
  });
}
