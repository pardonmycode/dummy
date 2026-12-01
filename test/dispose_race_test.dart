import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('DashboardWidgetsNotifier dispose race condition', () {
    test('save queue does not run after dispose', () async {
      final container = ProviderContainer();

      // Wait for initial load
      await container.read(dashboardWidgetsProvider.future);

      // Create the notifier
      final notifier = container.read(dashboardWidgetsProvider.notifier);

      // Add a widget to trigger a save
      notifier.addWidget('weather');

      // Dispose immediately
      container.dispose();

      // Wait a bit for the save queue to try to run
      await Future.delayed(const Duration(milliseconds: 100));

      // Should not throw "Bad state: Tried to use after dispose"
      // The save queue should check if disposed before saving
    }, timeout: const Timeout(Duration(seconds: 5)));

    test('load does not mutate state after dispose', () async {
      final container = ProviderContainer();

      // Wait for initial load
      await container.read(dashboardWidgetsProvider.future);

      // Force a save to queue up
      container.read(dashboardWidgetsProvider.notifier).addWidget('weather');

      // Dispose before save completes
      container.dispose();

      // Wait for save to complete
      await Future.delayed(const Duration(milliseconds: 100));

      // Should not throw
    }, timeout: const Timeout(Duration(seconds: 5)));
  });
}