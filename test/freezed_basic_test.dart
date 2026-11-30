import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetly/features/widgets/framework/widget_type_ids.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';
import 'package:widgetly/features/widgets/framework/widget_definition.dart';

void main() {
  test('basic freezed instance', () {
    const instance = WidgetInstance(
      id: 'test-id',
      widgetType: WidgetTypeIds.weather,
      size: WidgetSize.medium,
    );
    expect(instance.id, equals('test-id'));
    expect(instance.widgetType, equals(WidgetTypeIds.weather));
    expect(instance.size, equals(WidgetSize.medium));
    debugPrint('Instance: $instance');
    debugPrint('Type: ${instance.runtimeType}');
    
    final copy = instance.copyWith(size: WidgetSize.large);
    expect(copy.size, equals(WidgetSize.large));
    debugPrint('Copy: $copy');
  });
}
