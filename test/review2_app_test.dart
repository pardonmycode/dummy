import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetly/core/services/auth_client.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/ui/widget_card_builder.dart';
import 'package:widgetly/features/dashboard/ui/widget_detail_page.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/core/widget_data_repository.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_type_ids.dart';
import 'package:widgetly/features/widgets/data/api_errors.dart';
import 'package:widgetly/features/widgets/data/api_widget_data_repository.dart';
import 'package:widgetly/features/widgets/data/widget_data_repository_provider.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:widgetly/features/widgets/types/weight/weight_tracker_widget.dart';
import 'package:widgetly/features/widgets/ui/card/widget_card.dart';
import 'package:widgetly/features/widgets/core/goal_trend.dart';
import 'package:widgetly/generated/app_localizations.dart';

import 'test_helpers.dart';

/// Review 2: offline tiles (R2-M1), invalid answers (R2-L4), goal progress
/// and trend (R2-M9) and the detail page.

const _source = {'name': 'Widgetly Tracker', 'url': 'https://widgetly.example'};

final _registry = ProviderContainer().read(widgetRegistryProvider);

Map<String, dynamic> _answer(String widgetType) => {
  'schemaVersion': 1,
  'data': _registry.get(widgetType)!.sampleData,
  'sources': [_source],
  'generatedAt': '2026-12-06T18:00:00.000Z',
  'status': 'ok',
};

/// Answers with the sample data, or throws [failure] when it is set.
class _Repository implements WidgetDataRepository {
  Object? failure;
  int calls = 0;

  @override
  Future<Map<String, dynamic>> getData(
    String widgetType,
    Map<String, dynamic> config,
  ) async {
    calls++;
    if (failure case final error?) throw error;
    return _answer(widgetType);
  }

  @override
  Future<Map<String, dynamic>> refresh(
    String widgetType,
    Map<String, dynamic> config,
  ) => getData(widgetType, config);

  @override
  bool supportsEntries(String widgetType) => false;

  @override
  Future<void> addEntry(
    String widgetType,
    String instanceId,
    Map<String, dynamic> entry,
  ) => throw UnsupportedError('no entries');
}

/// The app's two pages for one widget: a tile on "/" and the detail page.
Future<ProviderContainer> _pumpTile(
  WidgetTester tester,
  _Repository repository, {
  String widgetType = WidgetTypeIds.weightTracker,
}) async {
  SharedPreferences.setMockInitialValues({
    'dashboard_widgets': jsonEncode([
      {'id': 'w', 'widgetType': widgetType, 'size': 'large'},
    ]),
  });
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              final widgets =
                  ref.watch(dashboardWidgetsProvider).value?.widgets ??
                  const [];
              if (widgets.isEmpty) return const SizedBox();
              final instance = widgets.single;
              return SizedBox(
                width: 400,
                height: 400,
                child: buildWidgetCard(
                  context,
                  ref,
                  instance,
                  ref.watch(widgetRegistryProvider).get(instance.widgetType)!,
                ),
              );
            },
          ),
        ),
      ),
      GoRoute(
        path: '/widget/:id',
        builder: (context, state) =>
            WidgetDetailPage(instanceId: state.pathParameters['id']!),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [widgetDataRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en')],
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
}

Future<AppLocalizations> _l10n() =>
    AppLocalizations.delegate.load(const Locale('en'));

WidgetCard _card(WidgetTester tester) =>
    tester.widget<WidgetCard>(find.byType(WidgetCard));

void main() {
  group('R2-M1 a failed request', () {
    testWidgets('offline, the tile shows its cached data', (tester) async {
      final repository = _Repository();
      final container = await _pumpTile(tester, repository);
      expect(_card(tester).state, WidgetDataState.ready);

      repository.failure = ApiTimeout(
        timeout: const Duration(seconds: 10),
        widgetType: 'x',
      );
      _card(tester).onRefresh!();
      await tester.pumpAndSettle();

      final l10n = await _l10n();
      expect(_card(tester).state, WidgetDataState.offline);
      expect(find.text('82.5 kg'), findsOneWidget); // the cached sample data
      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(find.text(l10n.errorLoading), findsNothing);
      expect(container.read(dashboardWidgetsProvider).hasValue, isTrue);
    });

    testWidgets(
      'a wrong request shows an error that can be refreshed and configured',
      (tester) async {
        final repository = _Repository();
        await _pumpTile(tester, repository, widgetType: WidgetTypeIds.weather);

        repository.failure = ApiHttpError(
          statusCode: 404,
          widgetType: 'weather',
        );
        _card(tester).onRefresh!();
        await tester.pumpAndSettle();

        final l10n = await _l10n();
        expect(_card(tester).state, WidgetDataState.error);
        expect(find.text(l10n.errorLoading), findsOneWidget);
        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        expect(find.text(l10n.refresh), findsOneWidget);
        expect(find.text(l10n.configure), findsOneWidget);
        expect(find.text(l10n.openDetails), findsOneWidget);

        // Refresh works from the error tile
        repository.failure = null;
        await tester.tap(find.text(l10n.refresh));
        await tester.pumpAndSettle();
        expect(_card(tester).state, WidgetDataState.ready);
      },
    );

    test('which failures are temporary', () {
      expect(
        isTemporaryFailure(ApiTimeout(timeout: Duration.zero, widgetType: 'x')),
        isTrue,
      );
      expect(
        isTemporaryFailure(ApiHttpError(statusCode: 503, widgetType: 'x')),
        isTrue,
      );
      expect(
        isTemporaryFailure(ApiHttpError(statusCode: 429, widgetType: 'x')),
        isTrue,
      );
      expect(isTemporaryFailure(http.ClientException('offline')), isTrue);
      expect(isTemporaryFailure(Exception('Backend could not load x')), isTrue);
      expect(
        isTemporaryFailure(ApiHttpError(statusCode: 404, widgetType: 'x')),
        isFalse,
      );
      expect(
        isTemporaryFailure(ApiParseError(widgetType: 'x', cause: 'bad')),
        isFalse,
      );
    });
  });

  group('R2-L4 an invalid answer', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    test(
      'counts as an error, so it does not replace the cached data',
      () async {
        for (final status in ['invalid', 'error']) {
          final repository = ApiWidgetDataRepository(
            baseUrl: 'http://server/api',
            client: AuthClient(
              createAuthService(),
              inner: MockClient(
                (_) async => http.Response(
                  jsonEncode({
                    'schemaVersion': 1,
                    'data': {},
                    'status': status,
                  }),
                  200,
                ),
              ),
            ),
          );
          await expectLater(
            repository.getData('parties', const {}),
            throwsA(
              predicate((e) => '$e'.contains('Backend could not load parties')),
            ),
            reason: status,
          );
        }
      },
    );

    test('stale data is still shown', () async {
      final repository = ApiWidgetDataRepository(
        baseUrl: 'http://server/api',
        client: AuthClient(
          createAuthService(),
          inner: MockClient(
            (_) async => http.Response(
              jsonEncode({
                'schemaVersion': 1,
                'data': {'events': []},
                'status': 'stale',
              }),
              200,
            ),
          ),
        ),
      );
      expect(
        (await repository.getData('parties', const {}))['status'],
        'stale',
      );
    });
  });

  group('R2-M9 goal progress', () {
    test('losing weight', () {
      expect(
        goalProgress(start: 85, current: 82.5, goal: 75),
        closeTo(0.25, 1e-9),
      );
      expect(goalReached(start: 85, current: 82.5, goal: 75), isFalse);
      expect(goalReached(start: 85, current: 74, goal: 75), isTrue);
      expect(
        goalProgress(start: 85, current: 90, goal: 75),
        0,
      ); // away from the goal
    });

    test('gaining weight', () {
      expect(
        goalProgress(start: 60, current: 62, goal: 65),
        closeTo(0.4, 1e-9),
      );
      expect(goalReached(start: 60, current: 62, goal: 65), isFalse);
      expect(goalReached(start: 60, current: 66, goal: 65), isTrue);
      expect(goalProgress(start: 60, current: 58, goal: 65), 0);
    });

    test('start at the goal', () {
      expect(goalReached(start: 70, current: 70, goal: 70), isTrue);
      expect(goalProgress(start: 70, current: 71, goal: 70), 0);
    });

    test('trends from the data', () {
      expect(Trend.parse('down'), Trend.falling);
      expect(Trend.parse('up'), Trend.rising);
      expect(Trend.parse('flat'), Trend.stable);
      expect(Trend.parse(null), Trend.stable);
    });

    testWidgets(
      'green towards the goal, amber away from it, grey when stable',
      (tester) async {
        late BuildContext context;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Builder(
              builder: (c) => SizedBox(
                key: const Key('x'),
                child: Builder(
                  builder: (c2) {
                    context = c2;
                    return const SizedBox();
                  },
                ),
              ),
            ),
          ),
        );
        Color color(Trend trend, {bool fallingIsGood = true}) => TrendBanner(
          trend: trend,
          text: '',
          fallingIsGood: fallingIsGood,
        ).color(context);
        expect(color(Trend.falling), context.appColors.success);
        expect(color(Trend.rising), context.appColors.warning);
        expect(color(Trend.stable), context.colors.onSurfaceVariant);
        expect(
          color(Trend.falling, fallingIsGood: false),
          context.appColors.warning,
        );
        expect(
          color(Trend.rising, fallingIsGood: false),
          context.appColors.success,
        );
      },
    );

    testWidgets('the body trackers show progress and every trend', (
      tester,
    ) async {
      final l10n = await _l10n();
      Future<void> show(
        WidgetDefinition<dynamic> definition,
        Map<String, dynamic> data,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: const [Locale('en')],
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 400,
                child: Builder(
                  builder: (context) => definition.buildViewFromData(
                    context,
                    WidgetData(data: data, generatedAt: DateTime(2026)),
                    WidgetDataState.ready,
                    const WidgetConfig(),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      double bar() => tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value!;
      final registry = _registry;

      // Weight: the sample is a quarter of the way to the goal
      final weight = registry.get(WidgetTypeIds.weightTracker)!;
      await show(weight, weight.sampleData);
      expect(bar(), closeTo(0.25, 1e-9));
      expect(find.text(l10n.weightToGoal('7.5')), findsOneWidget);
      await show(weight, {
        'current': 62.0,
        'goal': 65.0,
        'start': 60.0,
        'trend': 'up',
      });
      expect(bar(), closeTo(0.4, 1e-9));
      expect(find.text(l10n.weightToGain('3.0')), findsOneWidget);
      expect(find.text(l10n.goalReached), findsNothing);

      // Body fat: progress and a rising trend
      final bodyFat = registry.get(WidgetTypeIds.bodyFatTracker)!;
      await show(bodyFat, bodyFat.sampleData);
      expect(bar(), closeTo(2.5 / 7, 1e-9));
      await show(bodyFat, {
        'current': 23.0,
        'goal': 18.0,
        'start': 22.0,
        'trend': 'up',
      });
      expect(find.text(l10n.bodyFatRising), findsOneWidget);
      expect(find.byIcon(Icons.trending_up), findsOneWidget);

      // Resting heart rate: falling is improving, rising is shown as rising
      final heartRate = registry.get(WidgetTypeIds.heartRateTracker)!;
      await show(heartRate, heartRate.sampleData);
      expect(find.text(l10n.heartRateImproving), findsOneWidget);
      expect(find.byIcon(Icons.heart_broken), findsNothing);
      await show(heartRate, {
        'current': 80,
        'resting': 70,
        'max': 150,
        'trend': 'up',
      });
      expect(find.text(l10n.heartRateRising), findsOneWidget);
    });
  });

  group('detail page', () {
    testWidgets('"Open details" opens the widget on its own page', (
      tester,
    ) async {
      final repository = _Repository();
      await _pumpTile(tester, repository);
      final l10n = await _l10n();

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.openDetails));
      await tester.pumpAndSettle();

      expect(find.byType(WidgetDetailPage), findsOneWidget);
      expect(
        find.text(WeightTrackerWidget().name),
        findsOneWidget,
      ); // the app bar
      expect(find.text(l10n.sources), findsOneWidget);
      expect(
        find.text('${_source['name']} – ${_source['url']}'),
        findsOneWidget,
      );
      // Tile and page share the data: no second request
      expect(repository.calls, 1);

      await tester.tap(find.byTooltip(l10n.refresh));
      await tester.pumpAndSettle();
      expect(repository.calls, 2);
    });

    testWidgets('shows the full text size without overflowing', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      for (final type in [
        WidgetTypeIds.weightTracker,
        WidgetTypeIds.weather,
        WidgetTypeIds.parties,
      ]) {
        await _pumpTile(tester, _Repository(), widgetType: type);
        unawaited(
          GoRouter.of(tester.element(find.byType(WidgetCard)))
              .push('/widget/w'),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull, reason: type);
        final view = find.descendant(
          of: find.byType(WidgetDetailPage),
          matching: find.byType(WidgetStateView),
        );
        expect(view, findsOneWidget, reason: type);
        // Not clamped to the tile's limit
        expect(
          MediaQuery.textScalerOf(tester.element(view)).scale(1),
          2,
          reason: type,
        );
      }
    });

    testWidgets('a removed widget says so', (tester) async {
      final l10n = await _l10n();
      await _pumpTile(tester, _Repository());
      unawaited(
        GoRouter.of(tester.element(find.byType(WidgetCard)))
            .push('/widget/gibt-es-nicht'),
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.widgetGone), findsOneWidget);
    });
  });
}
