import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetly/core/models/tracker_base.dart';
import 'package:widgetly/features/widgets/framework/widget_data.dart';
import 'package:widgetly/features/widgets/framework/widget_definition.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';
import 'package:widgetly/features/widgets/parties/providers.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:widgetly/features/widgets/ui/base/widget_card.dart';
import 'package:widgetly/features/widgets/ui/types/nutrient_tracker/nutrient_trackers.dart';
import 'package:widgetly/features/widgets/ui/types/steps/steps_tracker_widget.dart';

import 'test_helpers.dart';

class _BlankTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(TileProvider.transparentImage);
}

/// Tile sizes on the narrowest screen with two columns (600 px).
const _tileSizes = {
  WidgetSize.small: Size(300, 300),
  WidgetSize.medium: Size(600, 300),
  WidgetSize.large: Size(600, 600),
};

void main() {
  setUp(setupTestEnvironment);
  tearDown(teardownTestEnvironment);

  final definitions =
      ProviderContainer().read(widgetRegistryProvider).getAll();

  // New widget types are covered automatically.
  for (final definition in definitions) {
    for (final size in definition.supportedSizes) {
      testWidgets('${definition.id} (${size.name}) shows its sample data',
          (tester) async {
        expect(definition.sampleData, isNotEmpty);

        await pumpApp(
          tester,
          ProviderScope(
            overrides: [
              tileProviderProvider.overrideWithValue(_BlankTileProvider()),
            ],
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
                  ),
                  state: WidgetDataState.ready,
                  config: const WidgetConfig(),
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
