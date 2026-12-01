import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetly/features/dashboard/ui/views/dashboard_view.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/widgets/framework/widget_type_ids.dart';

import 'test_helpers.dart';

void main() {
  tearDown(teardownTestEnvironment);

  testWidgets('dragging the first widget down by one swaps it with the second',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'dashboard_widgets': jsonEncode([
        {'id': 'a', 'widgetType': WidgetTypeIds.tasks},
        {'id': 'b', 'widgetType': WidgetTypeIds.calendar},
        {'id': 'c', 'widgetType': WidgetTypeIds.quickNotes},
      ]),
    });
    await pumpApp(tester, const ProviderScope(child: DashboardView()));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byIcon(Icons.edit));
    await tester.pump(const Duration(seconds: 1));

    // Long press and drag, as on a phone
    final rowHeight = tester.getTopLeft(find.byKey(const Key('b'))).dy -
        tester.getTopLeft(find.byKey(const Key('a'))).dy;
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('a'))),
    );
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(0, rowHeight * 1.1 / 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    final container = ProviderScope.containerOf(
      tester.element(find.byType(DashboardView)),
    );
    final ids = container
        .read(dashboardWidgetsProvider)
        .requireValue
        .widgets
        .map((widget) => widget.id);
    expect(ids, ['b', 'a', 'c']);
  });
}
