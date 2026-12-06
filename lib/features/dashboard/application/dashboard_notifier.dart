import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/core/models/result.dart';
import 'package:widgetly/features/dashboard/application/dashboard_state.dart';
import 'package:widgetly/features/dashboard/data/dashboard_repository.dart';
import 'package:widgetly/features/dashboard/data/dashboard_sync_service.dart';
import 'package:widgetly/features/dashboard/data/sync_metadata.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/widgets/core/widget_type_ids.dart';

/// Changes the dashboard and saves every change.
///
/// Every change also updates the [SyncMetadata] (timestamps per widget,
/// tombstones, order), so [sync] can merge with other devices.
class DashboardWidgetsNotifier extends AsyncNotifier<DashboardState> {
  static const _syncAttempts = 3;

  late DashboardRepository _repository;
  late SyncMetadataStore _metadataStore;
  SyncMetadata _metadata = const SyncMetadata();
  DateTime? _lastStamp;
  int _revision = 0;

  // Saves run one after another, so an older one cannot overwrite a newer one
  Future<void> _saveQueue = Future.value();

  /// The sync timestamps of the current widgets.
  SyncMetadata get syncMetadata => _metadata;

  @override
  Future<DashboardState> build() async {
    _repository = ref.watch(dashboardRepositoryProvider);
    _metadataStore = ref.watch(syncMetadataStoreProvider);
    try {
      final saved = await _repository.load();
      _metadata = await _loadMetadata();
      if (saved != null) return DashboardState(widgets: saved);

      final defaults = _defaultWidgets();
      _metadata = SyncMetadata(provisional: {for (final w in defaults) w.id});
      // Keep the generated IDs, because cached data is stored per ID
      await _save(defaults);
      return DashboardState(widgets: defaults);
    } catch (e) {
      debugPrint('[Dashboard] Loading failed: $e');
      return DashboardState(widgets: _defaultWidgets());
    }
  }

  /// Without metadata the next sync treats every widget as old, which
  /// loses nothing; so a read error must not cost the dashboard.
  Future<SyncMetadata> _loadMetadata() async {
    try {
      return await _metadataStore.load();
    } catch (e) {
      debugPrint('[Dashboard] Loading sync metadata failed: $e');
      return const SyncMetadata();
    }
  }

  static List<WidgetInstance> _defaultWidgets() => [
        WidgetInstance.create(
          widgetType: WidgetTypeIds.weather,
          config: {'location': 'Berlin'},
        ),
        WidgetInstance.create(
          widgetType: WidgetTypeIds.proteinTracker,
          config: {'goal': 150},
        ),
      ];

  DashboardState get _current =>
      state.value ?? const DashboardState(widgets: []);

  void undo() {
    if (_current.canUndo) _update(_current.undo());
  }

  void redo() {
    if (_current.canRedo) _update(_current.redo());
  }

  void addWidget(String widgetType, {Map<String, dynamic>? config}) {
    setWidgets([
      ..._current.widgets,
      WidgetInstance.create(widgetType: widgetType, config: config),
    ]);
  }

  void removeWidget(String id) {
    setWidgets(_current.widgets.where((w) => w.id != id).toList());
  }

  void duplicateWidget(String id) {
    final widgets = [..._current.widgets];
    final index = widgets.indexWhere((w) => w.id == id);
    if (index == -1) throw ArgumentError.value(id, 'id', 'Widget not found');
    setWidgets(widgets..insert(index + 1, widgets[index].clone()));
  }

  /// [newIndex] is the position after the widget was removed from [oldIndex].
  void moveWidget(int oldIndex, int newIndex) {
    final widgets = [..._current.widgets];
    final moved = widgets.removeAt(oldIndex);
    setWidgets(widgets..insert(newIndex, moved));
  }

  /// Moves widget [id] to the position of widget [targetId] (drag and drop
  /// in the grid). The widgets in between shift by one.
  void moveWidgetTo(String id, String targetId) {
    final widgets = _current.widgets;
    final from = widgets.indexWhere((w) => w.id == id);
    final to = widgets.indexWhere((w) => w.id == targetId);
    if (from == -1 || to == -1 || from == to) return;
    moveWidget(from, to);
  }

  void resizeWidget(String id, WidgetSize newSize) {
    _replace(id, (widget) => widget.copyWith(size: newSize));
  }

  void updateConfig(String id, Map<String, dynamic> newConfig) {
    _replace(id, (widget) => widget.copyWith(config: newConfig));
  }

  /// Replaces all widgets. Can be undone, like every other change.
  void setWidgets(List<WidgetInstance> widgets) {
    _update(_current.change(widgets));
  }

  void _replace(String id, WidgetInstance Function(WidgetInstance) change) {
    setWidgets([
      for (final widget in _current.widgets)
        widget.id == id ? change(widget) : widget,
    ]);
  }

  /// Sends this device's dashboard to the backend and takes over the merged
  /// result. If the user changes something meanwhile, syncs again with that.
  Future<Result<void, String>> sync() async {
    final service = ref.read(dashboardSyncServiceProvider);
    for (var attempt = 0; attempt < _syncAttempts; attempt++) {
      final revision = _revision;
      final widgets = _current.widgets;
      final metadata = _metadata;
      final result = await service.sync([
        metadata.toSyncRequest(widgets, DateTime.now().toUtc()),
      ]);
      if (!ref.mounted) return const Err('Cancelled');
      switch (result) {
        case Err(:final error):
          return Err(error);
        case Ok(value: final dashboards):
          if (revision != _revision) continue;
          final merged = dashboards
              .where((d) => d['sync_key'] == syncedDashboardKey)
              .firstOrNull;
          if (merged == null) return const Err('Invalid server response');
          final (synced, syncedMetadata) = metadata.applyMerged(merged);
          _metadata = syncedMetadata;
          if (listEquals(synced, widgets)) {
            unawaited(_save(widgets));
          } else {
            // Can be undone like any change; undo then counts as a new edit
            _update(_current.change(synced), stamp: false);
          }
          return const Ok(null);
      }
    }
    return const Err('The dashboard kept changing during the sync');
  }

  void _update(DashboardState next, {bool stamp = true}) {
    if (stamp) {
      _metadata = _metadata.recordChange(
        _current.widgets,
        next.widgets,
        _nextStamp(),
      );
    }
    _revision++;
    state = AsyncData(next);
    unawaited(_save(next.widgets));
  }

  /// Now in whole milliseconds (what the backend keeps), and always later
  /// than the stamp before, so an undo is newer than the deletion it undoes.
  DateTime _nextStamp() {
    var now = DateTime.fromMillisecondsSinceEpoch(
      DateTime.now().millisecondsSinceEpoch,
      isUtc: true,
    );
    final last = _lastStamp;
    if (last != null && !now.isAfter(last)) {
      now = last.add(const Duration(milliseconds: 1));
    }
    return _lastStamp = now;
  }

  Future<void> _save(List<WidgetInstance> widgets) {
    final repository = _repository;
    final metadataStore = _metadataStore;
    final metadata = _metadata;
    return _saveQueue = _saveQueue.then((_) async {
      try {
        await repository.save(widgets);
        await metadataStore.save(metadata);
      } catch (e) {
        debugPrint('[Dashboard] Saving failed: $e');
      }
    });
  }
}

final dashboardWidgetsProvider =
    AsyncNotifierProvider<DashboardWidgetsNotifier, DashboardState>(
      DashboardWidgetsNotifier.new,
    );
