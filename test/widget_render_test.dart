import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:widgetly/generated/app_localizations.dart';
import 'package:widgetly/features/widgets/framework/widget_data.dart';
import 'package:widgetly/features/widgets/framework/widget_definition.dart';
import 'package:widgetly/features/widgets/framework/widget_type_ids.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';
import 'package:widgetly/features/widgets/framework/widget_registry.dart';
import 'package:widgetly/features/widgets/ui/base/widget_card.dart';
import 'package:widgetly/features/widgets/ui/types/weather/weather_widget.dart';
import 'package:widgetly/features/widgets/ui/types/steps/steps_tracker_widget.dart';
import 'package:widgetly/features/widgets/ui/types/parties/parties_widget.dart';
import 'package:widgetly/features/widgets/parties/providers.dart';
import 'package:widgetly/features/widgets/ui/types/nutrient_tracker/nutrient_tracker_widget.dart';
import 'package:widgetly/features/dashboard/ui/views/widget_catalog.dart'
    show widgetRegistryProvider;

/// Mock tile provider that returns transparent tiles without network calls.
class MockTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return MemoryImage(TileProvider.transparentImage);
  }
}

void main() {
  setUp(() {
    // Reset locale for each test
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/text_scale_factor', null);
  });

  tearDown(() {
    // Clear mock handlers
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/text_scale_factor', null);
  });
  testWidgets('Weather widget renders at medium size', (tester) async {
    final registry = WidgetRegistry()..register(WeatherWidget());
    final definition = registry.get('weather')!;

    const instance = WidgetInstance(
      widgetType: WidgetTypeIds.weather,
      size: WidgetSize.medium,
      config: {'location': 'Berlin'},
    );
    final data = WidgetData.fromJson({
      'schemaVersion': 1,
      'data': {
        'temperature': 25.0,
        'condition': 'sunny',
        'icon': 'sunny',
        'hourly': [],
        'daily': [],
      },
      'generatedAt': '2026-01-01T00:00:00.000Z',
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          widgetRegistryProvider.overrideWith((ref) => registry),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            fl.GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en')],
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 300,
              child: WidgetCard(
                definition: definition,
                instance: instance,
                data: data,
                state: WidgetDataState.ready,
                config: WidgetConfig(instance.config),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.byType(WidgetCard), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsNothing);
  });

  testWidgets('Steps widget renders at medium size', (tester) async {
    final registry = WidgetRegistry()..register(StepsTrackerWidget());
    final definition = registry.get('steps_tracker')!;

    const instance = WidgetInstance(
      widgetType: 'steps_tracker',
      size: WidgetSize.medium,
    );
    final data = WidgetData.fromJson({
      'schemaVersion': 1,
      'data': {
        'steps': 8500,
        'goal': 10000,
      },
      'generatedAt': '2026-01-01T00:00:00.000Z',
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          widgetRegistryProvider.overrideWith((ref) => registry),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            fl.GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en')],
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 300,
              child: WidgetCard(
                definition: definition,
                instance: instance,
                data: data,
                state: WidgetDataState.ready,
                config: WidgetConfig(instance.config),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.byType(WidgetCard), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsNothing);
  });

  testWidgets('Protein widget renders at medium size', (tester) async {
    final registry = WidgetRegistry()
      ..register(NutrientTrackerWidget(
        nutrient: WidgetTypeIds.protein,
        unit: 'g',
        defaultGoalKey: 'goal',
        defaultGoal: 150,
      ));
    final definition = registry.get(WidgetTypeIds.proteinTracker)!;

    const instance = WidgetInstance(
      widgetType: WidgetTypeIds.proteinTracker,
      size: WidgetSize.medium,
    );
    final data = WidgetData.fromJson({
      'schemaVersion': 1,
      'data': {
        'consumed': 120,
        'goal': 150,
      },
      'generatedAt': '2026-01-01T00:00:00.000Z',
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          widgetRegistryProvider.overrideWith((ref) => registry),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            fl.GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en')],
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 300,
              child: WidgetCard(
                definition: definition,
                instance: instance,
                data: data,
                state: WidgetDataState.ready,
                config: WidgetConfig(instance.config),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.byType(WidgetCard), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsNothing);
  });

  testWidgets('Parties widget renders at large size', (tester) async {
    final registry = WidgetRegistry()..register(PartiesWidget());
    final definition = registry.get('parties')!;

    const instance = WidgetInstance(
      widgetType: 'parties',
      size: WidgetSize.large,
    );
    final data = WidgetData.fromJson({
      'schemaVersion': 1,
      'data': {
        'events': [
          {
            'name': 'Club Night',
            'venue': 'Kraftwerk',
            'time': '22:00',
            'lat': 52.51,
            'lng': 13.39,
          },
        ],
      },
      'generatedAt': '2026-01-01T00:00:00.000Z',
    });

    // Mock tile provider: in-memory tiles, no network calls
    final mockTileProvider = MockTileProvider();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          widgetRegistryProvider.overrideWith((ref) => registry),
          tileProviderProvider.overrideWith((ref) => mockTileProvider),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            fl.GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en')],
          home: Scaffold(
            body: SizedBox(
              width: 600,
              height: 400,
              child: WidgetCard(
                definition: definition,
                instance: instance,
                data: data,
                state: WidgetDataState.ready,
                config: WidgetConfig(instance.config),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.byType(WidgetCard), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsNothing);
  });

  testWidgets('Water widget renders at medium size', (tester) async {
    final registry = WidgetRegistry()
      ..register(NutrientTrackerWidget(
        nutrient: WidgetTypeIds.water,
        unit: 'ml',
        defaultGoalKey: 'goal',
        defaultGoal: 2000,
      ));
    final definition = registry.get(WidgetTypeIds.waterTracker)!;

    const instance = WidgetInstance(
      widgetType: WidgetTypeIds.waterTracker,
      size: WidgetSize.medium,
    );
    final data = WidgetData.fromJson({
      'schemaVersion': 1,
      'data': {
        'consumed': 1250,
        'goal': 2000,
      },
      'generatedAt': '2026-01-01T00:00:00.000Z',
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          widgetRegistryProvider.overrideWith((ref) => registry),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            fl.GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en')],
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 300,
              child: WidgetCard(
                definition: definition,
                instance: instance,
                data: data,
                state: WidgetDataState.ready,
                config: WidgetConfig(instance.config),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.byType(WidgetCard), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsNothing);
  });
}