import 'package:widgetly/features/widgets/framework/widget_data_repository.dart';
import 'package:widgetly/features/widgets/framework/widget_registry.dart';

/// Returns each widget's own sample data without network calls.
class MockWidgetDataProvider implements WidgetDataRepository {
  MockWidgetDataProvider(this._registry);

  final WidgetRegistry _registry;

  /// The sample data is fixed, so added entries would not be visible.
  @override
  bool supportsEntries(String widgetType) => false;

  @override
  Future<void> addEntry(
    String widgetType,
    String instanceId,
    Map<String, dynamic> entry,
  ) async {
    throw UnsupportedError('Sample data cannot be changed');
  }

  @override
  Future<Map<String, dynamic>> getData(
    String widgetType,
    Map<String, dynamic> config,
  ) async {
    final definition = _registry.get(widgetType);
    if (definition == null) {
      throw ArgumentError.value(widgetType, 'widgetType', 'is not registered');
    }
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 200));

    return {
      'schemaVersion': 2,
      'data': definition.sampleData,
      'sources': [
        {'name': 'Beispieldaten'},
      ],
      'generatedAt': DateTime.now().toIso8601String(),
    };
  }

  @override
  Future<Map<String, dynamic>> refresh(
    String widgetType,
    Map<String, dynamic> config,
  ) async {
    return getData(widgetType, config);
  }
}
