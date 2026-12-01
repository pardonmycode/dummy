import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetly/features/dashboard/application/widget_data_providers.dart';

void main() {
  group('WidgetDataProvider', () {
    test('is defined as an AutoDisposeFutureProviderFamily', () {
      expect(widgetDataProvider, isA<AutoDisposeFutureProviderFamily>());
    });
  });
}
