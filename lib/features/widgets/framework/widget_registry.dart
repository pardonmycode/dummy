import 'package:widgetly/features/widgets/framework/widget_definition.dart';

/// Central registry for all widget types.
///
/// Widgets must be registered before they can be used on the dashboard.
/// Call [register] once per widget type at app startup.
///
/// Example:
/// ```dart
/// final registry = WidgetRegistry();
/// registry.register(WeatherWidget());
/// registry.register(ProteinTrackerWidget());
///
/// // Later, look up by ID
/// final weather = registry.get('weather');
/// if (weather != null) {
///   final view = weather.buildViewFromData(context, data, state, config);
/// }
/// ```
class WidgetRegistry {
  final Map<String, WidgetDefinition<dynamic>> _widgets = {};

  /// Register a widget type.
  ///
  /// Throws [StateError] if a widget with the same ID is already registered.
  void register<T>(WidgetDefinition<T> widget) {
    if (_widgets.containsKey(widget.id)) {
      throw StateError('Widget with id "${widget.id}" is already registered.');
    }
    // Store as WidgetDefinition<dynamic> — T is only used for parseData/buildView
    // which are called through dynamic dispatch.
    _widgets[widget.id] = widget as WidgetDefinition<dynamic>;
  }

  /// Get a widget definition by id.
  WidgetDefinition<dynamic>? get(String id) {
    return _widgets[id];
  }

  /// Check if a widget is registered.
  bool contains(String id) {
    return _widgets.containsKey(id);
  }

  /// Get all registered widgets.
  List<WidgetDefinition<dynamic>> getAll() {
    return List.unmodifiable(_widgets.values);
  }

  /// Get widgets by category.
  List<WidgetDefinition<dynamic>> getByCategory(String category) {
    return _widgets.values.where((w) => w.category == category).toList();
  }

  /// Get all categories.
  List<String> getCategories() {
    final categories = <String>{};
    for (final w in _widgets.values) {
      categories.add(w.category);
    }
    return categories.toList();
  }
}
