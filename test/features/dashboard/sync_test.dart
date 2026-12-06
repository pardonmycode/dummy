import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetly/core/models/result.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/data/dashboard_sync_service.dart';
import 'package:widgetly/features/dashboard/data/sync_metadata.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/widgets/core/widget_type_ids.dart';

const _a = WidgetInstance(id: 'a', widgetType: WidgetTypeIds.weather);
const _b = WidgetInstance(id: 'b', widgetType: WidgetTypeIds.tasks);
const _json = {'content-type': 'application/json; charset=utf-8'};
const _c = WidgetInstance(id: 'c', widgetType: WidgetTypeIds.proteinTracker);
final _t0 = DateTime.utc(2026, 12, 6, 12);
final _t1 = _t0.add(const Duration(minutes: 1));

void main() {
  group('SyncMetadata.recordChange', () {
    test('stamps only the widget that changed', () {
      final changed = _b.copyWith(size: WidgetSize.large);
      final meta = const SyncMetadata().recordChange(
        [_a, _b],
        [_a, changed],
        _t0,
      );
      expect(meta.updatedAt, {'b': _t0});
      expect(meta.deleted, isEmpty);
      expect(meta.orderUpdatedAt, isNull);
    });

    test('a deleted widget leaves a tombstone, adding it back removes it', () {
      final deleted = const SyncMetadata().recordChange([_a, _b], [_a], _t0);
      expect(deleted.deleted, {'b': _t0});
      final restored = deleted.recordChange([_a], [_a, _b], _t1);
      expect(restored.deleted, isEmpty);
      expect(restored.updatedAt, {'b': _t1});
    });

    test('tombstones older than 90 days are dropped', () {
      final meta = SyncMetadata(
        deleted: {'old': _t0.subtract(const Duration(days: 91)), 'new': _t0},
      ).recordChange([_a], [_a, _b], _t0);
      expect(meta.deleted.keys, ['new']);
    });

    test('adding at the end and deleting do not count as sorting', () {
      final meta = const SyncMetadata()
          .recordChange([_a, _b], [_a, _b, _c], _t0)
          .recordChange([_a, _b, _c], [_a, _c], _t1);
      expect(meta.orderUpdatedAt, isNull);
    });

    test('moving and inserting in the middle count as sorting', () {
      expect(
        const SyncMetadata()
            .recordChange([_a, _b], [_b, _a], _t0)
            .orderUpdatedAt,
        _t0,
      );
      expect(
        const SyncMetadata()
            .recordChange([_a, _b], [_a, _c, _b], _t0)
            .orderUpdatedAt,
        _t0,
      );
    });

    test('untouched defaults stay provisional until they change', () {
      const fresh = SyncMetadata(provisional: {'a', 'b'});
      final moved = fresh.recordChange([_a, _b], [_b, _a], _t0);
      expect(moved.provisional, {'a', 'b'});
      final edited = fresh.recordChange(
        [_a, _b],
        [
          _a.copyWith(config: {'location': 'Köln'}),
          _b,
        ],
        _t0,
      );
      expect(edited.provisional, {'b'});
      // The backend never had a provisional widget, so no tombstone
      expect(fresh.recordChange([_a, _b], [_a], _t0).deleted, isEmpty);
    });
  });

  group('requests and answers', () {
    test('the request carries stamps, tombstones and the provisional flag', () {
      final meta = SyncMetadata(
        updatedAt: {'b': _t0},
        deleted: {
          'gone': _t1,
          'ancient': _t0.subtract(const Duration(days: 91)),
        },
        orderUpdatedAt: _t1,
        provisional: const {'a'},
      );
      final request = meta.toSyncRequest([_a, _b], _t1);

      expect(request['sync_key'], 'default');
      expect(request['orderUpdatedAt'], '2026-12-06T12:01:00.000Z');
      final widgets = request['widgets'] as List;
      expect(widgets, hasLength(3));
      expect(widgets[0], containsPair('provisional', true));
      expect((widgets[0] as Map).containsKey('updatedAt'), isFalse);
      expect(widgets[1], containsPair('updatedAt', '2026-12-06T12:00:00.000Z'));
      expect(widgets[2], {
        'id': 'gone',
        'deleted': true,
        'updatedAt': '2026-12-06T12:01:00.000Z',
      });
    });

    test('the merged answer becomes widgets and metadata', () {
      final (widgets, meta) = const SyncMetadata(provisional: {'a'})
          .applyMerged({
            'widgets': [
              {..._b.toJson(), 'updatedAt': '2026-12-06T12:00:00.000Z'},
              _a.toJson(),
              {
                'id': 'gone',
                'deleted': true,
                'updatedAt': '2026-12-06T12:01:00.000Z',
              },
              {'id': 'broken'},
              'garbage',
            ],
            'orderUpdatedAt': '2026-12-06T12:01:00.000Z',
          });

      expect(widgets, [_b, _a]);
      expect(meta.updatedAt, {'b': _t0});
      expect(meta.deleted, {'gone': _t1});
      expect(meta.orderUpdatedAt, _t1);
      expect(meta.provisional, isEmpty);
    });

    test('metadata survives a restart', () async {
      SharedPreferences.setMockInitialValues({});
      final store = SyncMetadataStore();
      final meta = SyncMetadata(
        updatedAt: {'a': _t0},
        deleted: {'b': _t1},
        orderUpdatedAt: _t1,
        provisional: const {'c'},
      );
      await store.save(meta);
      final loaded = await store.load();
      expect(loaded.updatedAt, meta.updatedAt);
      expect(loaded.deleted, meta.deleted);
      expect(loaded.orderUpdatedAt, meta.orderUpdatedAt);
      expect(loaded.provisional, meta.provisional);
    });

    test('unreadable metadata starts fresh', () async {
      SharedPreferences.setMockInitialValues({
        'dashboard_sync_meta': '{kaputt',
      });
      final loaded = await SyncMetadataStore().load();
      expect(loaded.updatedAt, isEmpty);
    });
  });

  group('the notifier', () {
    late List<Map<String, dynamic>> sent;
    late Future<http.Response> Function(Map<String, dynamic> body) answer;

    Future<(ProviderContainer, DashboardWidgetsNotifier)> start(
      List<WidgetInstance>? saved,
    ) async {
      SharedPreferences.setMockInitialValues({
        if (saved != null)
          'dashboard_widgets': jsonEncode([for (final w in saved) w.toJson()]),
      });
      sent = [];
      final server = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        sent.add(body);
        return answer(body);
      });
      final container = ProviderContainer(
        overrides: [
          dashboardSyncServiceProvider.overrideWithValue(
            DashboardSyncService(baseUrl: 'http://server/api', client: server),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(dashboardWidgetsProvider.future);
      return (container, container.read(dashboardWidgetsProvider.notifier));
    }

    List<WidgetInstance> widgets(ProviderContainer container) =>
        container.read(dashboardWidgetsProvider).requireValue.widgets;

    /// A server that answers with [widgets] as the merged dashboard.
    Future<http.Response> Function(Map<String, dynamic>) merged(
      List<Map<String, dynamic>> widgets,
    ) {
      return (_) async => http.Response(
        jsonEncode({
          'dashboards': [
            {'sync_key': 'default', 'widgets': widgets},
          ],
        }),
        200,
        headers: _json,
      );
    }

    test(
      'undo of a deletion makes the widget newer than its tombstone',
      () async {
        final (_, notifier) = await start([_a, _b]);
        notifier.removeWidget('b');
        final deletedAt = notifier.syncMetadata.deleted['b']!;

        notifier.undo();
        expect(notifier.syncMetadata.deleted, isEmpty);
        expect(
          notifier.syncMetadata.updatedAt['b']!.isAfter(deletedAt),
          isTrue,
        );

        notifier.redo();
        expect(notifier.syncMetadata.deleted['b']!.isAfter(deletedAt), isTrue);
      },
    );

    test('the first start marks the defaults as provisional', () async {
      final (container, notifier) = await start(null);
      expect(notifier.syncMetadata.provisional, {
        for (final w in widgets(container)) w.id,
      });
    });

    test('sync sends the dashboard and takes over the merged one', () async {
      final (container, notifier) = await start([_a, _b]);
      notifier.updateConfig('a', {'location': 'Köln'});
      answer = merged([
        {
          ..._a.toJson(),
          'config': {'location': 'Köln'},
        },
        {..._c.toJson(), 'updatedAt': '2026-12-06T12:00:00.000Z'},
        {'id': 'b', 'deleted': true, 'updatedAt': '2026-12-06T12:01:00.000Z'},
      ]);

      expect(await notifier.sync(), isA<Ok<void, String>>());

      final widgetsSent = (sent.single['dashboards'] as List).single['widgets'];
      expect([for (final w in widgetsSent as List) w['id']], ['a', 'b']);
      expect(widgetsSent[0]['config'], {'location': 'Köln'});
      expect(widgetsSent[0]['updatedAt'], isNotNull);
      expect([for (final w in widgets(container)) w.id], ['a', 'c']);
      expect(notifier.syncMetadata.deleted.keys, ['b']);

      // The synced state is saved, including the metadata
      await Future<void>.delayed(Duration.zero);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('dashboard_sync_meta'), contains('"b"'));
    });

    test('a change during the sync is sent again, not overwritten', () async {
      final (container, notifier) = await start([_a]);
      var calls = 0;
      answer = (body) async {
        calls++;
        if (calls == 1) notifier.addWidget(WidgetTypeIds.tasks);
        final sentWidgets = (body['dashboards'] as List).single['widgets'];
        return http.Response(
          jsonEncode({
            'dashboards': [
              {'sync_key': 'default', 'widgets': sentWidgets},
            ],
          }),
          200,
          headers: _json,
        );
      };

      expect(await notifier.sync(), isA<Ok<void, String>>());

      expect(calls, 2);
      expect(widgets(container), hasLength(2));
    });

    test('a failed sync changes nothing', () async {
      final (container, notifier) = await start([_a, _b]);
      answer = (_) async => http.Response('', 500);

      final result = await notifier.sync();

      expect(result, isA<Err<void, String>>());
      expect(widgets(container), [_a, _b]);
    });

    test('an answer without the dashboard is an error', () async {
      final (_, notifier) = await start([_a]);
      answer = (_) async => http.Response('{"message": "Layouts synced"}', 200);
      expect(await notifier.sync(), isA<Err<void, String>>());
    });
  });
}
