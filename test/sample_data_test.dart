import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetly/core/models/tracker_base.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/widgets/types/parties/tile_provider.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:widgetly/features/widgets/ui/card/widget_card.dart';
import 'package:widgetly/features/widgets/types/nutrient_tracker/nutrient_trackers.dart';
import 'package:widgetly/features/widgets/types/steps/steps_tracker_widget.dart';

import 'test_helpers.dart';

class _BlankTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(TileProvider.transparentImage);
}

/// The smallest tiles in the app: three columns at 800 px width
/// (cell = (800 - 2 * 8) / 3 ≈ 261 px, see ResponsiveGridConfig).
const _tileSizes = {
  WidgetSize.small: Size(261, 261),
  WidgetSize.medium: Size(530, 261),
  WidgetSize.large: Size(530, 530),
};

void main() {
  setUp(setupTestEnvironment);
  tearDown(teardownTestEnvironment);

  final definitions =
      ProviderContainer().read(widgetRegistryProvider).getAll();

  // New widget types are covered automatically. 2.0 is the largest system
  // font size (200 %) that the tiles must handle without overflow (5.6).
  for (final textScale in [1.0, 2.0]) {
    for (final definition in definitions) {
      for (final size in definition.supportedSizes) {
        final scale = textScale == 1.0 ? '' : ', text x$textScale';
        testWidgets('${definition.id} (${size.name}$scale) shows its sample data',
            (tester) async {
          expect(definition.sampleData, isNotEmpty);

          await pumpApp(
            tester,
            ProviderScope(
              overrides: [
                tileProviderProvider.overrideWithValue(_BlankTileProvider()),
              ],
              child: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(textScale),
                  ),
                  child: Center(
                    child: SizedBox.fromSize(
                      size: _tileSizes[size],
                      child: WidgetCard(
                        definition: definition,
                        instance: WidgetInstance(
                          id: 'test',
                          widgetType: definition.id,
                          size: size,
                        ),
                        data: WidgetData(
                          data: definition.sampleData,
                          generatedAt: DateTime.now(),
                          // The source line takes space below the widget
                          sources: const [{'name': 'Beispiel'}],
                        ),
                        state: WidgetDataState.ready,
                        config: const WidgetConfig(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump(const Duration(seconds: 1));

          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  for (final tracker in nutrientTrackers) {
    testWidgets('${tracker.id} counts its sample entries', (tester) async {
      final data = tracker.sampleData;
      final total = TrackerBase(
        target: 1,
        unit: tracker.unit,
        entries: [
          for (final entry in data['entries'] as List)
            TrackerEntry.fromJson(Map<String, dynamic>.from(entry as Map)),
        ],
      ).getPeriodTotal();
      expect(total, greaterThan(0));

      await pumpApp(
        tester,
        Builder(
          builder: (context) => tracker.buildViewFromData(
            context,
            WidgetData(data: data, generatedAt: DateTime.now()),
            WidgetDataState.ready,
            const WidgetConfig(),
          ),
        ),
      );
      expect(find.text('0'), findsNothing);
    });
  }

  test('steps sample data sets the distance', () {
    final widget = StepsTrackerWidget();
    final data = widget.parseData(
      WidgetData(data: widget.sampleData, generatedAt: DateTime.now()),
    );
    expect(data.distanceKm, 4.8);
  });
}
