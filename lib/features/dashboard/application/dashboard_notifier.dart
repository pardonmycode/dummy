import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/features/dashboard/application/dashboard_state.dart';
import 'package:widgetly/features/dashboard/data/dashboard_repository.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/widgets/core/widget_type_ids.dart';

/// Changes the dashboard and saves every change.
class DashboardWidgetsNotifier extends AsyncNotifier<DashboardState> {
  late DashboardRepository _repository;

  // Saves run one after another, so an older one cannot overwrite a newer one
  Future<void> _saveQueue = Future.value();

  @override
  Future<DashboardState> build() async {
    _repository = ref.watch(dashboardRepositoryProvider);
    try {
      final saved = await _repository.load();
      if (saved != null) return DashboardState(widgets: saved);

      final defaults = _defaultWidgets();
      // Keep the generated IDs, because cached data is stored per ID
      await _save(defaults);
      return DashboardState(widgets: defaults);
    } catch (e) {
      debugPrint('[Dashboard] Loading failed: $e');
      return DashboardState(widgets: _defaultWidgets());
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

  void _update(DashboardState next) {
    state = AsyncData(next);
    unawaited(_save(next.widgets));
  }

  Future<void> _save(List<WidgetInstance> widgets) {
    final repository = _repository;
    return _saveQueue = _saveQueue.then((_) async {
      try {
        await repository.save(widgets);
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
