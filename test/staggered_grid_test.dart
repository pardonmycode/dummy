import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Staggered grid layout', () {
    testWidgets('Widgets render with different sizes in staggered grid',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3.0;

      // Build a simple staggered grid with different sized items
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StaggeredGrid.count(
              crossAxisCount: 3,
              mainAxisSpacing: 8.0,
              crossAxisSpacing: 8.0,
              children: [
                Container(color: Colors.red, height: 100),
                Container(color: Colors.blue, height: 200),
                Container(color: Colors.green, height: 150),
              ],
            ),
          ),
        ),
      );

      // Verify grid uses staggered layout
      final staggeredGrid = find.byType(StaggeredGrid);
      expect(staggeredGrid, findsOneWidget,
          reason: 'Should use StaggeredGrid for layout');

      // Verify all three containers are rendered
      expect(find.byType(Container), findsNWidgets(3));
    });
  });
}