import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetly/features/dashboard/ui/views/dashboard_view.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';
import 'package:widgetly/features/widgets/framework/widget_type_ids.dart';

import 'test_helpers.dart';

/// Regression test for R2: "Load more" used to replace the visible widgets,
/// which left the dashboard empty.
void main() {
  Future<void> pumpDashboard(WidgetTester tester, int count) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({
      'dashboard_widgets': jsonEncode([
        for (var i = 0; i < count; i++)
          WidgetInstance(id: 'w$i', widgetType: WidgetTypeIds.weather).toJson(),
      ]),
    });
    await pumpApp(tester, const ProviderScope(child: DashboardView()));
    await tester.pumpAndSettle(const Duration(seconds: 1));
  }

  List<Key?> visibleTiles(WidgetTester tester) => tester
      .widgetList<StaggeredGridTile>(find.byType(StaggeredGridTile))
      .map((tile) => tile.key)
      .toList();

  testWidgets('no "Load more" button when all widgets fit', (tester) async {
    await pumpDashboard(tester, 2);

    expect(visibleTiles(tester), const [Key('w0'), Key('w1')]);
    expect(find.text('Load more'), findsNothing);
  });

  testWidgets('"Load more" keeps the widgets that were already visible',
      (tester) async {
    await pumpDashboard(tester, 20);
    expect(visibleTiles(tester), [for (var i = 0; i < 12; i++) Key('w$i')]);

    final button = find.text('Load more');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(visibleTiles(tester), [for (var i = 0; i < 20; i++) Key('w$i')]);
    expect(button, findsNothing);
  });
}
