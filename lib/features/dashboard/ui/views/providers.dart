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

export 'widget_catalog.dart' show widgetRegistryProvider;

// Singleton Uuid instance
const _uuid = Uuid();

// Environment variable to switch between mock and API data sources
const bool _useApi = bool.fromEnvironment('USE_API', defaultValue: false);
const String _apiBaseUrl =
    String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8000/api');

// Dashboard state providers
final isEditingProvider = StateProvider<bool>((ref) => false);
final isSyncingProvider = StateProvider<bool>((ref) => false);
final activeDashboardProvider = StateProvider<String?>((ref) => null);

/// Repository provider — switches between Mock and API based on USE_API env var.
/// This is the single source of truth for all widget data.
final widgetDataRepositoryProvider = Provider<WidgetDataRepository>((ref) {
  if (_useApi) {
    debugPrint('[Provider] Using API data source: $_apiBaseUrl');
    return ApiWidgetDataRepository(baseUrl: _apiBaseUrl);
  }
  debugPrint('[Provider] Using Mock data source');
  return MockWidgetDataProvider();
});

/// State notifier for dashboard widgets with persistence and undo/redo
class DashboardWidgetsNotifier extends StateNotifier<List<WidgetInstance>> {
  // Undo/Redo history — bounded to 50 entries
  final List<List<WidgetInstance>> _undoStack = [];
  final List<List<WidgetInstance>> _redoStack = [];
  static const _maxUndo = 50;

  // Track disposed state to prevent race conditions
  bool _disposed = false;

  DashboardWidgetsNotifier() : super([]) {
    unawaited(_loadWidgets());
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  // Queue to serialize save operations and prevent race conditions
  Future<void> _saveQueue = Future.value();

  /// Push current state to undo history (bounded).
  void pushUndo() {
    _undoStack.add(List.from(state));
    if (_undoStack.length > _maxUndo) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  /// Undo last change.
  void undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(List.from(state));
    state = _undoStack.removeLast();
    unawaited(_saveWidgets());
  }

  /// Redo last undone change.
  void redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(List.from(state));
    state = _redoStack.removeLast();
    unawaited(_saveWidgets());
  }

  /// Check if undo is possible.
  bool get canUndo => _undoStack.isNotEmpty;

  /// Check if redo is possible.
  bool get canRedo => _redoStack.isNotEmpty;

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
    final widget = WidgetInstance.create(
      widgetType: widgetType,
      config: config,
    );
    state = [...state, widget];
    unawaited(_saveWidgets());
  }

  void removeWidget(String id) {
    pushUndo();
    state = state.where((w) => w.id != id).toList();
    unawaited(_saveWidgets());
  }

  void duplicateWidget(String id) {
    pushUndo();
    final original = state.firstWhere((w) => w.id == id, orElse: () => throw Exception('Widget not found: $id'));
    final duplicate = original.clone();
    final index = state.indexWhere((w) => w.id == id);
    final widgets = List<WidgetInstance>.from(state);
    widgets.insert(index + 1, duplicate);
    state = widgets;
    unawaited(_saveWidgets());
  }

  void moveWidget(int oldIndex, int newIndex) {
    pushUndo();
    final widgets = List<WidgetInstance>.from(state);
    final item = widgets.removeAt(oldIndex);
    widgets.insert(newIndex, item);
    state = widgets;
    unawaited(_saveWidgets());
  }

  void resizeWidget(String id, WidgetSize newSize) {
    pushUndo();
    state = state
        .map((w) => w.id == id ? w.copyWith(size: newSize) : w)
        .toList();
    unawaited(_saveWidgets());
  }

  void updateConfig(String id, Map<String, dynamic> newConfig) {
    pushUndo();
    state = state
        .map((w) => w.id == id ? w.copyWith(config: newConfig) : w)
        .toList();
    unawaited(_saveWidgets());
  }

  void setWidgets(List<WidgetInstance> widgets) {
    pushUndo();
    state = widgets;
    unawaited(_saveWidgets());
  }

  Future<void> _loadWidgets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString('dashboard_widgets');
      // Check disposed before accessing state (race condition fix)
      if (_disposed) return;
      if (json != null) {
        final List<dynamic> data = jsonDecode(json);
        state = data
            .map(
              (item) => WidgetInstance.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();
      } else {
        state = _defaultWidgets();
        unawaited(_saveWidgets());
      }
    } on FormatException catch (e) {
      if (_disposed) return;
      debugPrint('[DashboardWidgetsNotifier] Failed to parse widgets JSON: $e');
      state = _defaultWidgets();
    } on PlatformException catch (e) {
      if (_disposed) return;
      debugPrint('[DashboardWidgetsNotifier] Failed to load widgets (platform): $e');
      state = _defaultWidgets();
    } catch (e) {
      if (_disposed) return;
      debugPrint('[DashboardWidgetsNotifier] Failed to load widgets: $e');
      state = _defaultWidgets();
    }
  }

  /// Save widgets to persistent storage, serializing multiple save calls.
  Future<void> _saveWidgets() async {
    // Chain saves to prevent race conditions
    _saveQueue = _saveQueue.then((_) => _doSaveWidgets());
  }

  Future<void> _doSaveWidgets() async {
    // Check if disposed before accessing state (race condition fix)
    if (_disposed) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonEncode(state.map((w) => w.toJson()).toList());
      await prefs.setString('dashboard_widgets', json);
    } on FormatException catch (e) {
      if (!_disposed) {
        debugPrint('[DashboardWidgetsNotifier] Failed to encode widgets JSON: $e');
      }
    } on PlatformException catch (e) {
      if (!_disposed) {
        debugPrint('[DashboardWidgetsNotifier] Failed to save widgets (platform): $e');
      }
    } catch (e) {
      if (!_disposed) {
        debugPrint('[DashboardWidgetsNotifier] Failed to save widgets: $e');
      }
    }
  }
}

final dashboardWidgetsProvider =
    StateNotifierProvider<DashboardWidgetsNotifier, List<WidgetInstance>>((
      ref,
    ) {
      return DashboardWidgetsNotifier();
    });