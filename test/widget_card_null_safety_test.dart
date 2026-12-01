import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:widgetly/features/widgets/framework/widget_data.dart';
import 'package:widgetly/features/widgets/ui/base/widget_card.dart';
import 'package:widgetly/features/widgets/framework/widget_definition.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';

// Concrete test implementation of WidgetDefinition
class TestWidgetDefinition extends WidgetDefinition<dynamic> {
  @override
  String get id => 'test';
  @override
  String get name => 'Test';
  @override
  String get description => 'Test widget';
  @override
  String get category => 'test';
  @override
  IconData get icon => Icons.info;
  @override
  Color get color => Colors.blue;

  @override
  Map<String, dynamic> get sampleData => const {};

  @override
  dynamic parseData(WidgetData? data) => data?.data ?? {};

  @override
  Widget buildView(
    BuildContext context,
    dynamic data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    return const Text('Test');
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('WidgetCard null safety', () {
    test('handles null sources gracefully', () {
      final data = WidgetData(
        data: {},
        sources: [],
        generatedAt: DateTime.now(),
      );

      final card = WidgetCard(
        definition: TestWidgetDefinition(),
        instance: const WidgetInstance(
          id: 'test-1',
          widgetType: 'test',
        ),
        data: data,
        state: WidgetDataState.ready,
        config: const WidgetConfig(),
      );

      // Should not throw
      expect(card, isNotNull);
    });

    test('handles missing name in source gracefully', () {
      final data = WidgetData(
        data: {},
        sources: [{}], // Empty source object, no 'name'
        generatedAt: DateTime.now(),
      );

      final card = WidgetCard(
        definition: TestWidgetDefinition(),
        instance: const WidgetInstance(
          id: 'test-1',
          widgetType: 'test',
        ),
        data: data,
        state: WidgetDataState.ready,
        config: const WidgetConfig(),
      );

      // Should not throw
      expect(card, isNotNull);
    });
  });
}
