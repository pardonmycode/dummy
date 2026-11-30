import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:widgetly/features/widgets/framework/widget_definition.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';
import 'package:widgetly/features/widgets/framework/widget_type_ids.dart';
import 'package:widgetly/features/widgets/framework/widget_data_repository.dart';
import 'package:widgetly/features/widgets/framework/mock_widget_data_provider.dart';
import 'package:widgetly/features/widgets/framework/api_widget_data_repository.dart';
import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/core/services/auth_service.dart';

export 'widget_catalog.dart' show widgetRegistryProvider;

// Singleton Uuid instance
const _uuid = Uuid();

// Environment variable to switch between mock and API data sources
const bool kUseApi = bool.fromEnvironment('USE_API', defaultValue: false);

// Q8: DashboardState holds widgets + undo/redo state
class DashboardState {
  final List<WidgetInstance> widgets;
  final bool canUndo;
  final bool canRedo;

  DashboardState({
    required this.widgets,
    this.canUndo = false,
    this.canRedo = false,
  });

  DashboardState copyWith({
    List<WidgetInstance>? widgets,
    bool? canUndo,
    bool? canRedo,
  }) {
    return DashboardState(
      widgets: widgets ?? this.widgets,
      canUndo: canUndo ?? this.canUndo,
      canRedo: canRedo ?? this.canRedo,
    );
  }
}

// M9: Migrated legacy providers to modern Notifier<bool> style
class IsEditingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() {
    state = !state;
  }
}

class IsSyncingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setSyncing(bool value) {
    state = value;
  }
}

final isEditingProvider = NotifierProvider<IsEditingNotifier, bool>(IsEditingNotifier.new);
final isSyncingProvider = NotifierProvider<IsSyncingNotifier, bool>(IsSyncingNotifier.new);

/// Repository provider — switches between Mock and API based on USE_API env var.
/// This is the single source of truth for all widget data.
final widgetDataRepositoryProvider = Provider<WidgetDataRepository>((ref) {
  if (kUseApi) {
    final authService = ref.watch(authServiceProvider);
    debugPrint('[Provider] Using API data source: ${AppConfig.apiBaseUrl}');
    return ApiWidgetDataRepository(
      baseUrl: AppConfig.apiBaseUrl,
      authService: authService,
    );
  }
  debugPrint('[Provider] Using Mock data source');
  return MockWidgetDataProvider();
});

// P3: Migrated from StateNotifier to AsyncNotifier
// The build() method loads from SharedPreferences and returns initial state.
// No manual _disposed flag — AsyncNotifier handles lifecycle.
class DashboardWidgetsNotifier extends AsyncNotifier<DashboardState> {
  // Undo/Redo history — bounded to 50 entries
  final List<List<WidgetInstance>> _undoStack = [];
  final List<List<WidgetInstance>> _redoStack = [];
  static const _maxUndo = 50;

  // Queue to serialize save operations and prevent race conditions
  Future<void> _saveQueue = Future.value();

  @override
  Future<DashboardState> build() async {
    return _loadWidgets();
  }

  /// Push current state to undo history (bounded).
  void pushUndo() {
    final current = state.value?.widgets ?? [];
    _undoStack.add(List.from(current));
    if (_undoStack.length > _maxUndo) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
    _updateUndoRedoState();
  }

  /// Undo last change.
  void undo() {
    if (_undoStack.isEmpty) return;
    final current = state.value?.widgets ?? [];
    _redoStack.add(List.from(current));
    final previous = _undoStack.removeLast();
    final newState = state.value ?? DashboardState(widgets: []);
    state = AsyncData(newState.copyWith(
      widgets: previous,
      canUndo: _undoStack.isNotEmpty,
      canRedo: true,
    ));
    unawaited(_saveWidgets());
  }

  /// Redo last undone change.
  void redo() {
    if (_redoStack.isEmpty) return;
    final current = state.value?.widgets ?? [];
    _undoStack.add(List.from(current));
    final next = _redoStack.removeLast();
    final newState = state.value ?? DashboardState(widgets: []);
    state = AsyncData(newState.copyWith(
      widgets: next,
      canUndo: true,
      canRedo: _redoStack.isNotEmpty,
    ));
    unawaited(_saveWidgets());
  }

  void _updateUndoRedoState() {
    if (state.value != null) {
      final newState = state.value ?? DashboardState(widgets: []);
    state = AsyncData(newState.copyWith(
        canUndo: _undoStack.isNotEmpty,
        canRedo: _redoStack.isNotEmpty,
      ));
    }
  }

  static List<WidgetInstance> _defaultWidgets() {
    return [
      WidgetInstance(
        id: _uuid.v4(),
        widgetType: WidgetTypeIds.weather,
        size: WidgetSize.medium,
        config: {'location': 'Berlin'},
      ),
      WidgetInstance(
        id: _uuid.v4(),
        widgetType: WidgetTypeIds.proteinTracker,
        size: WidgetSize.medium,
        config: {'goal': 150},
      ),
    ];
  }

  void addWidget(String widgetType, {Map<String, dynamic>? config}) {
    pushUndo();
    final current = state.value?.widgets ?? [];
    final widget = WidgetInstance.create(
      widgetType: widgetType,
      config: config,
    );
    final newState = state.value ?? DashboardState(widgets: []);
    state = AsyncData(newState.copyWith(widgets: [...current, widget]));
    unawaited(_saveWidgets());
  }

  void removeWidget(String id) {
    pushUndo();
    final current = state.value?.widgets ?? [];
    final newState = state.value ?? DashboardState(widgets: []);
    state = AsyncData(newState.copyWith(
      widgets: current.where((w) => w.id != id).toList(),
    ));
    unawaited(_saveWidgets());
  }

  void duplicateWidget(String id) {
    pushUndo();
    final current = state.value?.widgets ?? [];
    final original = current.firstWhere(
      (w) => w.id == id,
      orElse: () => throw Exception('Widget not found: $id'),
    );
    final duplicate = original.clone();
    final index = current.indexWhere((w) => w.id == id);
    final widgets = List<WidgetInstance>.from(current);
    widgets.insert(index + 1, duplicate);
    final newState = state.value ?? DashboardState(widgets: []);
    state = AsyncData(newState.copyWith(widgets: widgets));
    unawaited(_saveWidgets());
  }

  void moveWidget(int oldIndex, int newIndex) {
    pushUndo();
    final current = state.value?.widgets ?? [];
    final widgets = List<WidgetInstance>.from(current);
    final item = widgets.removeAt(oldIndex);
    widgets.insert(newIndex, item);
    final newState = state.value ?? DashboardState(widgets: []);
    state = AsyncData(newState.copyWith(widgets: widgets));
    unawaited(_saveWidgets());
  }

  void resizeWidget(String id, WidgetSize newSize) {
    pushUndo();
    final current = state.value?.widgets ?? [];
    final newState = state.value ?? DashboardState(widgets: []);
    state = AsyncData(newState.copyWith(
      widgets: current
          .map((w) => w.id == id ? w.copyWith(size: newSize) : w)
          .toList(),
    ));
    unawaited(_saveWidgets());
  }

  void updateConfig(String id, Map<String, dynamic> newConfig) {
    pushUndo();
    final current = state.value?.widgets ?? [];
    final newState = state.value ?? DashboardState(widgets: []);
    state = AsyncData(newState.copyWith(
      widgets: current
          .map((w) => w.id == id ? w.copyWith(config: newConfig) : w)
          .toList(),
    ));
    unawaited(_saveWidgets());
  }

  void setWidgets(List<WidgetInstance> widgets) {
    pushUndo();
    final newState = state.value ?? DashboardState(widgets: []);
    state = AsyncData(newState.copyWith(widgets: widgets));
    unawaited(_saveWidgets());
  }

  /// Load widgets from SharedPreferences (called from build() for P3).
  Future<DashboardState> _loadWidgets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString('dashboard_widgets');
      if (json != null) {
        final List<dynamic> data = jsonDecode(json);
        final widgets = data
            .map(
              (item) => WidgetInstance.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();
        return DashboardState(widgets: widgets);
      } else {
        final defaults = _defaultWidgets();
        // Save defaults immediately
        final prefs = await SharedPreferences.getInstance();
        final json = jsonEncode(defaults.map((w) => w.toJson()).toList());
        await prefs.setString('dashboard_widgets', json);
        return DashboardState(widgets: defaults);
      }
    } on FormatException catch (e) {
      debugPrint('[DashboardWidgetsNotifier] Failed to parse widgets JSON: $e');
      return DashboardState(widgets: _defaultWidgets());
    } on PlatformException catch (e) {
      debugPrint('[DashboardWidgetsNotifier] Failed to load widgets (platform): $e');
      return DashboardState(widgets: _defaultWidgets());
    } catch (e) {
      debugPrint('[DashboardWidgetsNotifier] Failed to load widgets: $e');
      return DashboardState(widgets: _defaultWidgets());
    }
  }

  /// Save widgets to persistent storage, serializing multiple save calls.
  Future<void> _saveWidgets() async {
    // Chain saves to prevent race conditions
    _saveQueue = _saveQueue.then((_) => _doSaveWidgets());
  }

  Future<void> _doSaveWidgets() async {
    try {
      final widgets = state.value?.widgets ?? [];
      final prefs = await SharedPreferences.getInstance();
      final json = jsonEncode(widgets.map((w) => w.toJson()).toList());
      await prefs.setString('dashboard_widgets', json);
    } on FormatException catch (e) {
      debugPrint('[DashboardWidgetsNotifier] Failed to encode widgets JSON: $e');
    } on PlatformException catch (e) {
      debugPrint('[DashboardWidgetsNotifier] Failed to save widgets (platform): $e');
    } catch (e) {
      debugPrint('[DashboardWidgetsNotifier] Failed to save widgets: $e');
    }
  }
}

final dashboardWidgetsProvider =
    AsyncNotifierProvider<DashboardWidgetsNotifier, DashboardState>(
  DashboardWidgetsNotifier.new,
);