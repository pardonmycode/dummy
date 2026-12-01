// Real app against the real backend. Start it with tool/run_e2e.sh.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/core/models/result.dart';
import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/features/auth/ui/login_page.dart';
import 'package:widgetly/features/dashboard/data/dashboard_sync_service.dart';
import 'package:widgetly/features/dashboard/ui/dashboard_view.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/main.dart' show WidgetlyApp;

const _email = 'e2e@example.com';
const _password = 'e2e-password';

void main() {
  LiveTestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null; // allow real HTTP requests

  Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (finder.evaluate().isNotEmpty) return;
    }
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .toList();
    fail('Not found within 10 s: $finder\nVisible texts: $texts');
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await pumpUntil(tester, finder);
    await tester.ensureVisible(finder);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(finder);
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> submitLogin(WidgetTester tester, String password) async {
    await tester.enterText(find.byKey(const Key('login_email')), _email);
    await tester.enterText(find.byKey(const Key('login_password')), password);
    await tap(tester, find.byKey(const Key('login_submit')));
  }

  testWidgets('register, login, data, sync, logout and invalid token',
      (tester) async {
    expect(AppConfig.fromEnvironment().useApi, isTrue, reason: 'Run this test with tool/run_e2e.sh');
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});

    // Without a token the app opens the login page
    await tester.pumpWidget(const ProviderScope(child: WidgetlyApp()));
    await pumpUntil(tester, find.byType(LoginPage));
    expect(find.byType(DashboardView), findsNothing);

    // Registering also logs in and shows real data
    await tap(tester, find.byKey(const Key('login_toggle')));
    await tester.enterText(find.byKey(const Key('login_name')), 'E2E');
    await submitLogin(tester, _password);
    await pumpUntil(tester, find.byType(DashboardView));
    await pumpUntil(tester, find.text('17.5°C'));
    expect(find.text('Bewölkt'), findsOneWidget);
    await pumpUntil(tester, find.text('0g of 150g'));
    expect(find.text('Error loading'), findsNothing);

    // A new entry reaches the database and comes back
    await tap(tester, find.byKey(const Key('add_protein_tracker')));
    await tester.enterText(find.byKey(const Key('entry_value')), '30');
    await tap(tester, find.byKey(const Key('entry_save')));
    await pumpUntil(tester, find.text('30g of 150g'));

    // Sync: upload the layout and download the same one
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DashboardView)),
    );
    final sync = container.read(dashboardSyncServiceProvider);
    final layout = container
        .read(dashboardWidgetsProvider)
        .requireValue
        .widgets
        .map((widget) => widget.toJson())
        .toList();
    expect(
      await sync.syncToServer([
        {'name': 'E2E', 'widgets': layout},
      ]),
      isA<Ok<bool, String>>(),
    );
    final download = await sync.syncFromServer();
    expect(download, isA<Ok<List<Map<String, dynamic>>, String>>());
    final dashboards =
        (download as Ok<List<Map<String, dynamic>>, String>).value;
    expect(dashboards.single['widgets'], hasLength(layout.length));
    expect(
      [for (final w in dashboards.single['widgets'] as List) w['id']],
      [for (final w in layout) w['id']],
    );
    expect(
      await sync.getTemplates(),
      isA<Ok<List<Map<String, dynamic>>, String>>(),
    );

    // Logout removes the token and the cached data
    await tap(tester, find.byKey(const Key('open_settings')));
    await tap(tester, find.byKey(const Key('logout')));
    await pumpUntil(tester, find.byType(LoginPage));
    expect(await container.read(authServiceProvider).getToken(), isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getKeys().where((key) => key.startsWith('widget_cache_')),
      isEmpty,
    );

    // A wrong password is rejected, the right one works
    await submitLogin(tester, 'wrong-password');
    await pumpUntil(tester, find.text('Wrong email or password'));
    expect(find.byType(LoginPage), findsOneWidget);
    await submitLogin(tester, _password);
    await pumpUntil(tester, find.text('30g of 150g'));

    // After a restart with a token the backend rejects, the app asks for login
    await tester.pumpWidget(const SizedBox());
    FlutterSecureStorage.setMockInitialValues({
      'widgetly_access_token': 'invalid',
    });
    await tester.pumpWidget(
      ProviderScope(key: UniqueKey(), child: const WidgetlyApp()),
    );
    await pumpUntil(tester, find.byType(LoginPage));
    final restarted = ProviderScope.containerOf(
      tester.element(find.byType(LoginPage)),
    );
    expect(await restarted.read(authServiceProvider).getToken(), isNull);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
