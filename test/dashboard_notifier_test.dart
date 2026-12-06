import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/application/dashboard_state.dart';
import 'package:widgetly/features/dashboard/data/dashboard_repository.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/widgets/core/widget_type_ids.dart';

class _InMemoryRepository implements DashboardRepository {
  _InMemoryRepository([this.saved]);

  List<WidgetInstance>? saved;
  Object? loadError;

  /// The first load reads at once but answers when this completes.
  Completer<void>? firstLoad;

  /// The delay of each save, in order.
  final saveDelays = <Duration>[];

  @override
  Future<List<WidgetInstance>?> load() async {
    final read = saved;
    final wait = firstLoad?.future;
    firstLoad = null;
    if (wait != null) await wait;
    if (loadError case final error?) throw error;
    return read;
  }

  @override
  Future<void> save(List<WidgetInstance> widgets) async {
    if (saveDelays.isNotEmpty) {
      await Future<void>.delayed(saveDelays.removeAt(0));
    }
    saved = widgets;
  }
}

const _a = WidgetInstance(id: 'a', widgetType: WidgetTypeIds.weather);
const _b = WidgetInstance(id: 'b', widgetType: WidgetTypeIds.tasks);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<(ProviderContainer, DashboardWidgetsNotifier)> start(
    _InMemoryRepository repository,
  ) async {
    final container = ProviderContainer(
      overrides: [dashboardRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(dashboardWidgetsProvider.future);
    return (container, container.read(dashboardWidgetsProvider.notifier));
  }

  List<String> ids(ProviderContainer container) => [
        for (final widget
            in container.read(dashboardWidgetsProvider).requireValue.widgets)
          widget.id,
      ];

  test('the first start saves the default widgets with their IDs', () async {
    final repository = _InMemoryRepository();
    final (container, _) = await start(repository);

    expect(
      repository.saved!.map((widget) => widget.widgetType),
      [WidgetTypeIds.weather, WidgetTypeIds.proteinTracker],
    );
    expect(ids(container), repository.saved!.map((widget) => widget.id));
  });

  test('an empty saved dashboard stays empty', () async {
    final (container, _) = await start(_InMemoryRepository([]));
    expect(ids(container), isEmpty);
  });

  test('unreadable data shows the defaults but is not overwritten', () async {
    final repository = _InMemoryRepository([_a])
      ..loadError = const FormatException();
    final (container, notifier) = await start(repository);

    expect(ids(container), hasLength(2));
    expect(repository.saved, [_a]);
    // Untouched defaults: a sync does not add them to the server (R2-L12)
    expect(notifier.syncMetadata.provisional, ids(container).toSet());
  });

  test('undo and redo restore and save the widgets', () async {
    final repository = _InMemoryRepository([_a, _b]);
    final (container, notifier) = await start(repository);

    notifier.removeWidget('a');
    expect(ids(container), ['b']);

    notifier.undo();
    expect(ids(container), ['a', 'b']);
    await pumpEventQueue();
    expect(repository.saved, [_a, _b]);

    notifier.redo();
    expect(ids(container), ['b']);
    await pumpEventQueue();
    expect(repository.saved, [_b]);
  });

  test('resize, configure and duplicate change only that widget', () async {
    final (container, notifier) = await start(_InMemoryRepository([_a, _b]));

    notifier
      ..resizeWidget('a', WidgetSize.large)
      ..updateConfig('a', {'location': 'Köln'})
      ..duplicateWidget('a');

    final widgets =
        container.read(dashboardWidgetsProvider).requireValue.widgets;
    expect(widgets, hasLength(3));
    for (final widget in widgets.take(2)) {
      expect(widget.size, WidgetSize.large);
      expect(widget.config, {'location': 'Köln'});
    }
    expect(widgets[1].id, isNot('a'));
    expect(widgets[2], _b);
  });

  test('a slow save does not overwrite a newer one', () async {
    final repository = _InMemoryRepository([_a, _b])
      ..saveDelays.addAll([const Duration(milliseconds: 50), Duration.zero]);
    final (_, notifier) = await start(repository);

    notifier
      ..removeWidget('a')
      ..removeWidget('b');
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(repository.saved, isEmpty);
  });

  test('a change is still saved if the provider is disposed right after it', () async {
    final repository = _InMemoryRepository([_a, _b]);
    final (container, notifier) = await start(repository);

    notifier.removeWidget('a');
    container.dispose();
    await pumpEventQueue();

    expect(repository.saved, [_b]);
  });

  test('a load that a newer one overtook changes nothing', () async {
    final firstLoad = Completer<void>();
    final repository = _InMemoryRepository()..firstLoad = firstLoad;
    final container = ProviderContainer(
      overrides: [dashboardRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    container.listen(dashboardWidgetsProvider, (_, _) {});
    await pumpEventQueue();

    // For example the user changes while the first load still runs
    container.invalidate(dashboardWidgetsProvider);
    final shown = await container.read(dashboardWidgetsProvider.future);
    firstLoad.complete();
    await pumpEventQueue();

    final notifier = container.read(dashboardWidgetsProvider.notifier);
    expect(repository.saved, shown.widgets);
    expect(notifier.syncMetadata.provisional, {
      for (final widget in shown.widgets) widget.id,
    });
  });

  group('DashboardState', () {
    test('a new change clears the redo history', () {
      final state = const DashboardState(widgets: [])
          .change([_a])
          .undo()
          .change([_b]);

      expect(state.canRedo, isFalse);
      expect(state.redo().widgets, [_b]);
    });

    test('keeps a limited number of undo steps', () {
      var state = const DashboardState(widgets: []);
      for (var i = 0; i < DashboardState.maxUndo + 10; i++) {
        state = state.change([_a]);
      }

      var steps = 0;
      while (state.canUndo) {
        state = state.undo();
        steps++;
      }
      expect(steps, DashboardState.maxUndo);
    });
  });
}
