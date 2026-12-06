import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetly/features/dashboard/application/widget_data_providers.dart';

void main() {
  group('WidgetDataProvider', () {
    test('is an auto-dispose FutureProvider family', () {
      expect(widgetDataProvider, isA<FutureProviderFamily>());
      expect(widgetDataProvider('any').isAutoDispose, isTrue);
    });
  });
}
