// Reference images of every widget in every size, light and dark (6.3).
//
// Text and anti-aliasing render slightly differently on each operating
// system, so the images are made and compared on Linux only: in CI, and
// locally with tool/update_goldens.sh (Docker). Elsewhere the tests skip.
@Tags(['golden'])
library;

import 'dart:io';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:widgetly/features/widgets/types/parties/tile_provider.dart';
import 'package:widgetly/features/widgets/ui/card/widget_card.dart';
import 'package:widgetly/generated/app_localizations.dart';

import '../test_helpers.dart';

class _BlankTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(TileProvider.transparentImage);
}

/// The tile sizes on a tablet (see sample_data_test.dart).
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
  final themes = {'light': AppTheme.light(), 'dark': AppTheme.dark()};

  for (final definition in definitions) {
    for (final size in definition.supportedSizes) {
      for (final MapEntry(key: themeName, value: theme) in themes.entries) {
        final name = '${definition.id}_${size.name}_$themeName';
        testWidgets(name, skip: !Platform.isLinux, (tester) async {
          final tile = _tileSizes[size]!;
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = tile + const Offset(16, 16);
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                tileProviderProvider.overrideWithValue(_BlankTileProvider()),
              ],
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: theme,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: const [Locale('de')],
                home: Scaffold(
                  body: Center(
                    child: SizedBox.fromSize(
                      size: tile,
                      child: WidgetCard(
                        definition: definition,
                        instance: WidgetInstance(
                          id: 'golden',
                          widgetType: definition.id,
                          size: size,
                        ),
                        data: WidgetData(
                          data: definition.sampleData,
                          generatedAt: DateTime(2026, 12, 6, 12),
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

          await expectLater(
            find.byType(WidgetCard),
            matchesGoldenFile('images/$name.png'),
          );
        });
      }
    }
  }
}
