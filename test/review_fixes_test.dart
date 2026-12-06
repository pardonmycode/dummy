// Regression tests for the findings of the Flutter review
// (see docs/todo/TODO_Offen.md).
// Each group names the item it covers.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/generated/app_localizations.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/data/dashboard_sync_service.dart';
import 'package:widgetly/features/dashboard/ui/dashboard_view.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/core/widget_data_repository.dart';
import 'package:widgetly/features/widgets/data/widget_data_repository_provider.dart';
import 'package:widgetly/main.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/widgets/core/widget_type_ids.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:widgetly/features/widgets/types/parties/tile_provider.dart';
import 'package:widgetly/features/widgets/ui/card/widget_card.dart';

import 'test_helpers.dart';

class _BlankTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(TileProvider.transparentImage);
}

/// A widget with one field of each kind, for the configuration dialog.
class _ConfigurableWidget extends WidgetDefinition<void> {
  @override
  String get id => 'configurable';
  @override
  String get name => 'Configurable';
  @override
  String get description => '';
  @override
  String get category => 'Test';
  @override
  IconData get icon => Icons.settings;
  @override
  Map<String, dynamic> get sampleData => const {};
  @override
  List<WidgetConfigField> get configFields => const [
        WidgetConfigField(key: 'city', label: 'City', type: 'string', defaultValue: 'Berlin'),
        WidgetConfigField(key: 'alerts', label: 'Alerts', type: 'bool', defaultValue: false),
      ];
  @override
  void parseData(WidgetData? data) {}
  @override
  Widget buildView(
    BuildContext context,
    void data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) =>
      const SizedBox();
}

/// Counts how often widget data is loaded.
class _CountingRepository implements WidgetDataRepository {
  int calls = 0;

  @override
  Future<Map<String, dynamic>> getData(String widgetType, Map<String, dynamic> config) async {
    calls++;
    return {
      'schemaVersion': 1,
      'data': <String, dynamic>{},
      'generatedAt': '2026-01-01T00:00:00.000Z',
      'status': 'ok',
    };
  }

  @override
  Future<Map<String, dynamic>> refresh(String widgetType, Map<String, dynamic> config) =>
      getData(widgetType, config);

  @override
  bool supportsEntries(String widgetType) => false;

  @override
  Future<void> addEntry(String widgetType, String instanceId, Map<String, dynamic> entry) =>
      throw UnsupportedError('no entries');
}

/// Pumps [child] like the app does: ProviderScope above MaterialApp, so
/// dialogs and pushed routes can read providers too.
Future<void> pumpScoped(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en')],
        home: Scaffold(body: child),
      ),
    ),
  );
}

/// Starts the dashboard with the given widgets saved on the device.
Future<ProviderContainer> pumpDashboard(
  WidgetTester tester,
  List<Map<String, dynamic>> widgets,
) async {
  SharedPreferences.setMockInitialValues({
    'dashboard_widgets': jsonEncode(widgets),
  });
  await pumpScoped(tester, const DashboardView());
  await tester.pump(const Duration(seconds: 1));
  return ProviderScope.containerOf(tester.element(find.byType(DashboardView)));
}

List<String> widgetIds(ProviderContainer container) => [
      for (final widget
          in container.read(dashboardWidgetsProvider).requireValue.widgets)
        widget.id,
    ];

const _threeWidgets = [
  {'id': 'a', 'widgetType': WidgetTypeIds.tasks, 'size': 'small'},
  {'id': 'b', 'widgetType': WidgetTypeIds.calendar, 'size': 'small'},
  {'id': 'c', 'widgetType': WidgetTypeIds.quickNotes, 'size': 'small'},
];

void main() {
  tearDown(teardownTestEnvironment);

  group('1.6 / 5.4 share dialog', () {
    testWidgets('is titled "Share layout" and copies to the clipboard',
        (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null));

      await pumpDashboard(tester, _threeWidgets);
      await tester.tap(find.byIcon(Icons.share));
      await tester.pumpAndSettle();

      expect(find.text('Share layout'), findsWidgets);
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();

      expect(copied, isNotNull);
      final exported = jsonDecode(copied!) as Map;
      expect((exported['dashboard'] as Map)['widgets'], hasLength(3));
      expect(find.text('Layout copied'), findsOneWidget);
    });
  });

  group('5.4 import dialog', () {
    testWidgets('keeps the pasted text when the keyboard opens and imports it',
        (tester) async {
      final container = await pumpDashboard(tester, _threeWidgets);
      await tester.tap(find.byIcon(Icons.import_contacts));
      await tester.pumpAndSettle();
      expect(find.text('Import layout'), findsOneWidget);

      final layout = jsonEncode({
        'version': 2,
        'dashboard': {
          'id': 'default',
          'widgets': [
            {'id': 'x', 'widgetType': WidgetTypeIds.weather},
          ],
        },
      });
      await tester.enterText(find.byKey(const Key('import_layout_field')), layout);

      // The keyboard opening rebuilds the dialog
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(find.text(layout), findsOneWidget);

      await tester.tap(find.text('Import'));
      await tester.pumpAndSettle();

      final widgets = container.read(dashboardWidgetsProvider).requireValue.widgets;
      expect(widgets.map((w) => w.widgetType), [WidgetTypeIds.weather]);
      expect(widgets.single.id, isNot('x'), reason: 'imported widgets get new IDs');
      expect(find.text('Layout imported'), findsOneWidget);
    });
  });

  group('1.7 templates', () {
    testWidgets('a template can be undone from the snack bar', (tester) async {
      final container = await pumpDashboard(tester, _threeWidgets);
      await tester.tap(find.byIcon(Icons.grid_on));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fitness'));
      await tester.pumpAndSettle();

      final types = container
          .read(dashboardWidgetsProvider)
          .requireValue
          .widgets
          .map((w) => w.widgetType);
      expect(types, [
        WidgetTypeIds.stepsTracker,
        WidgetTypeIds.proteinTracker,
        WidgetTypeIds.waterTracker,
        WidgetTypeIds.weightTracker,
      ]);

      await tester.tap(find.widgetWithText(SnackBarAction, 'Undo'));
      await tester.pumpAndSettle();
      expect(widgetIds(container), ['a', 'b', 'c']);
    });
  });

  group('1.8 configuration dialog', () {
    Future<Map<String, dynamic>?> open(WidgetTester tester) async {
      Map<String, dynamic>? saved;
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showWidgetConfigDialog(
              context: context,
              definition: _ConfigurableWidget(),
              instance: const WidgetInstance(id: 'w', widgetType: 'configurable'),
              onConfigSaved: (_, config) => saved = config,
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return saved;
    }

    testWidgets('the switch can be toggled and is saved', (tester) async {
      Map<String, dynamic>? saved;
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showWidgetConfigDialog(
              context: context,
              definition: _ConfigurableWidget(),
              instance: const WidgetInstance(id: 'w', widgetType: 'configurable'),
              onConfigSaved: (_, config) => saved = config,
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value, isFalse);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value, isTrue);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      expect(saved, {'city': 'Berlin', 'alerts': true});
      expect(tester.takeException(), isNull);
    });

    testWidgets('closing does not use disposed controllers', (tester) async {
      await open(tester);
      await tester.tap(find.text('Cancel'));
      // Step through the closing animation, where the form is still shown
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 30));
      }
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(tester.takeException(), isNull);

      // Tapping outside closes it, too
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('1.10 / 4.6 parties map', () {
    Future<void> pumpParties(WidgetTester tester) async {
      final definition = ProviderContainer()
          .read(widgetRegistryProvider)
          .get(WidgetTypeIds.parties)!;
      await pumpScoped(
        tester,
        overrides: [tileProviderProvider.overrideWithValue(_BlankTileProvider())],
        SizedBox(
            width: 600,
            height: 600,
            child: WidgetCard(
              definition: definition,
              instance: const WidgetInstance(
                id: 'p',
                widgetType: WidgetTypeIds.parties,
                size: WidgetSize.large,
              ),
              data: WidgetData(data: definition.sampleData, generatedAt: DateTime(2026)),
              state: WidgetDataState.ready,
              config: const WidgetConfig(),
            ),
          ),
      );
      await tester.pumpAndSettle();
    }

    int flagsOf(WidgetTester tester) => tester
        .widget<FlutterMap>(find.byType(FlutterMap))
        .options
        .interactionOptions
        .flags;

    testWidgets('the tile map does not take drag gestures and credits OSM',
        (tester) async {
      await pumpParties(tester);

      expect(flagsOf(tester), InteractiveFlag.none);
      final tiles = tester.widget<TileLayer>(find.byType(TileLayer));
      expect(tiles.urlTemplate, isNot(contains('{s}')));
      expect(find.text('© OpenStreetMap'), findsOneWidget);
    });

    testWidgets('tapping the map opens a full-screen map', (tester) async {
      await pumpParties(tester);
      await tester.tap(find.byKey(const Key('open_event_map')));
      await tester.pumpAndSettle();

      expect(find.byType(WidgetCard), findsNothing);
      expect(flagsOf(tester) & InteractiveFlag.drag, InteractiveFlag.drag);
      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    });
  });

  group('4.2 drag and drop in the grid', () {
    testWidgets('dropping a widget on another moves it to that position',
        (tester) async {
      final container = await pumpDashboard(tester, _threeWidgets);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('a'))),
      );
      await tester.pump(const Duration(milliseconds: 600)); // long press
      final target = tester.getCenter(find.byKey(const Key('c')));
      final start = tester.getCenter(find.byKey(const Key('a')));
      for (var i = 1; i <= 10; i++) {
        await gesture.moveTo(Offset.lerp(start, target, i / 10)!);
        await tester.pump(const Duration(milliseconds: 20));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(widgetIds(container), ['b', 'c', 'a']);
    });
  });

  group('5.6 accessibility', () {
    testWidgets('a widget card announces its name and state', (tester) async {
      final handle = tester.ensureSemantics();
      final definition = _ConfigurableWidget();
      await pumpApp(
        tester,
        SizedBox(
          width: 300,
          height: 300,
          child: WidgetCard(
            definition: definition,
            instance: const WidgetInstance(id: 'w', widgetType: 'configurable'),
            state: WidgetDataState.error,
            config: const WidgetConfig(),
          ),
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('Configurable.*error')),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('5.1 theme', () {
    test('both themes carry the status colors', () {
      expect(AppTheme.light().extension<AppColors>(), AppColors.light);
      expect(AppTheme.dark().extension<AppColors>(), AppColors.dark);
    });

    testWidgets('status colors fall back without the app theme', (tester) async {
      late AppColors colors;
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        home: Builder(builder: (context) {
          colors = context.appColors;
          return const SizedBox();
        }),
      ));
      expect(colors, AppColors.dark);
    });
  });

  group('6.4 edit, add, move, resize, restart', () {
    testWidgets('the layout is still there after a restart', (tester) async {
      await pumpDashboard(tester, _threeWidgets);

      // Add a widget from the catalog
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      final weatherName = ProviderContainer()
          .read(widgetRegistryProvider)
          .get(WidgetTypeIds.weather)!
          .name;
      await tester.tap(find.text(weatherName).last);
      await tester.pumpAndSettle();

      // Edit mode: make the new widget large, then move it to the top
      await tester.tap(find.byIcon(Icons.edit));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.format_size).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Large').last);
      await tester.pumpAndSettle();

      final container =
          ProviderScope.containerOf(tester.element(find.byType(DashboardView)));
      final newId = widgetIds(container).last;
      container.read(dashboardWidgetsProvider.notifier).moveWidgetTo(newId, 'a');
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();

      // Restart: a new ProviderScope reads the saved layout again
      await tester.pumpWidget(const SizedBox());
      await pumpScoped(tester, const DashboardView());
      await tester.pump(const Duration(seconds: 1));
      final restarted =
          ProviderScope.containerOf(tester.element(find.byType(DashboardView)));
      final widgets =
          restarted.read(dashboardWidgetsProvider).requireValue.widgets;

      expect(widgets.map((w) => w.id), [newId, 'a', 'b', 'c']);
      expect(widgets.first.widgetType, WidgetTypeIds.weather);
      expect(widgets.first.size, WidgetSize.large);

      // Let the sample-data loads of the restarted dashboard finish
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('4.5 app lifecycle', () {
    testWidgets('returning to the app reloads the widgets', (tester) async {
      SharedPreferences.setMockInitialValues({
        'dashboard_widgets': jsonEncode([
          {'id': 'a', 'widgetType': WidgetTypeIds.tasks},
        ]),
      });
      final repository = _CountingRepository();
      await tester.pumpWidget(ProviderScope(
        overrides: [widgetDataRepositoryProvider.overrideWithValue(repository)],
        child: const WidgetlyApp(),
      ));
      await tester.pumpAndSettle();
      final before = repository.calls;
      expect(before, greaterThan(0));

      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();

      expect(repository.calls, greaterThan(before));
    });
  });

  group('1.3 pull to refresh', () {
    testWidgets('pulling down reloads every widget', (tester) async {
      SharedPreferences.setMockInitialValues({
        'dashboard_widgets': jsonEncode(_threeWidgets),
      });
      final repository = _CountingRepository();
      await pumpScoped(
        tester,
        const DashboardView(),
        overrides: [widgetDataRepositoryProvider.overrideWithValue(repository)],
      );
      await tester.pumpAndSettle();
      final before = repository.calls;
      expect(before, 3);

      await tester.fling(find.byType(SingleChildScrollView).first, const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      expect(repository.calls, before + 3);
    });
  });

  group('1.5 sync messages', () {
    Future<List<http.Request>> pumpWithServer(
      WidgetTester tester, {
      int status = 200,
    }) async {
      final requests = <http.Request>[];
      final server = MockClient((request) async {
        requests.add(request);
        return http.Response(
          jsonEncode({
            'dashboards': [
              {
                'sync_key': 'default',
                'widgets': [
                  {'id': 'z', 'widgetType': WidgetTypeIds.weather},
                ],
              },
            ],
          }),
          status,
        );
      });
      SharedPreferences.setMockInitialValues({
        'dashboard_widgets': jsonEncode(_threeWidgets),
      });
      await pumpScoped(
        tester,
        const DashboardView(),
        overrides: [
          dashboardSyncServiceProvider.overrideWithValue(
            DashboardSyncService(baseUrl: 'http://server/api', client: server),
          ),
        ],
      );
      await tester.pump(const Duration(seconds: 1));
      return requests;
    }

    testWidgets('one button merges with the server and says so', (tester) async {
      final requests = await pumpWithServer(tester);
      await tester.tap(find.byIcon(Icons.cloud_sync));
      await tester.pumpAndSettle();

      expect(requests.single.method, 'POST');
      final sent = jsonDecode(requests.single.body) as Map<String, dynamic>;
      expect(
        (sent['dashboards'] as List).single['widgets'],
        hasLength(_threeWidgets.length),
      );
      final container =
          ProviderScope.containerOf(tester.element(find.byType(DashboardView)));
      expect(widgetIds(container), ['z']);
      expect(find.text('Layout synced'), findsOneWidget);
    });

    testWidgets('a failed sync keeps the widgets and says why', (tester) async {
      await pumpWithServer(tester, status: 500);
      await tester.tap(find.byIcon(Icons.cloud_sync));
      await tester.pumpAndSettle();

      final container =
          ProviderScope.containerOf(tester.element(find.byType(DashboardView)));
      expect(widgetIds(container), hasLength(_threeWidgets.length));
      expect(find.text('Sync failed: Server returned 500'), findsOneWidget);
    });
  });
}
