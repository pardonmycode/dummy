// Real app against the real backend. Start it with tool/run_e2e.sh.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/core/models/result.dart';
import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/features/auth/ui/login_page.dart';
import 'package:widgetly/features/dashboard/data/dashboard_sync_service.dart';
import 'package:widgetly/features/dashboard/ui/dashboard_view.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/widgets/core/widget_type_ids.dart';
import 'package:widgetly/main.dart' show WidgetlyApp;

const _email = 'e2e@example.com';
const _nextEmail = 'e2e-next@example.com';
const _password = 'e2e-password';
const _storage = FlutterSecureStorage();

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

  Future<void> submitLogin(
    WidgetTester tester,
    String password, {
    String email = _email,
  }) async {
    await tester.enterText(find.byKey(const Key('login_email')), email);
    await tester.enterText(find.byKey(const Key('login_password')), password);
    await tap(tester, find.byKey(const Key('login_submit')));
  }

  testWidgets('register, login, data, sync, logout and invalid token', (
    tester,
  ) async {
    expect(
      AppConfig.fromEnvironment().useApi,
      isTrue,
      reason: 'Run this test with tool/run_e2e.sh',
    );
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

    // Sync: the first device brings its default widgets to the server
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DashboardView)),
    );
    final dashboard = container.read(dashboardWidgetsProvider.notifier);
    List<WidgetInstance> localWidgets() =>
        container.read(dashboardWidgetsProvider).requireValue.widgets;
    expect(await dashboard.sync(), isA<Ok<void, String>>());
    expect(localWidgets(), hasLength(2));
    final weather = localWidgets().firstWhere(
      (w) => w.widgetType == WidgetTypeIds.weather,
    );
    final protein = localWidgets().firstWhere(
      (w) => w.widgetType == WidgetTypeIds.proteinTracker,
    );

    // A second device raises the protein goal, this one deletes the weather
    final api = AppConfig.fromEnvironment().apiBaseUrl;
    final auth = container.read(authServiceProvider);
    Map<String, String> authHeaders(String? token) => {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
    final tablet = await http.post(
      Uri.parse('$api/dashboard/sync'),
      headers: authHeaders(await auth.getToken()),
      body: jsonEncode({
        'dashboards': [
          {
            'sync_key': 'default',
            'widgets': [
              {
                ...protein.toJson(),
                'config': {'goal': 200},
                'updatedAt': DateTime.now().toUtc().toIso8601String(),
              },
            ],
          },
        ],
      }),
    );
    expect(tablet.statusCode, 200);
    dashboard.removeWidget(weather.id);
    expect(await dashboard.sync(), isA<Ok<void, String>>());
    await pumpUntil(tester, find.text('30g of 200g'));
    expect([for (final w in localWidgets()) w.id], [protein.id]);
    final stored = jsonDecode(
      (await http.get(
        Uri.parse('$api/dashboard/sync'),
        headers: authHeaders(await auth.getToken()),
      )).body,
    ) as Map<String, dynamic>;
    expect(
      [
        for (final w in (stored['dashboards'] as List).single['widgets'])
          w['id'],
      ],
      [protein.id],
    );
    expect(
      await container.read(dashboardSyncServiceProvider).getTemplates(),
      isA<Ok<List<Map<String, dynamic>>, String>>(),
    );

    // An access token the backend rejects is refreshed without a new login,
    // and the request (with its body) is sent again
    final firstRefresh = await _storage.read(key: 'widgetly_refresh_token');
    expect(firstRefresh, isNotNull);
    await _storage.write(key: 'widgetly_access_token', value: 'expired');
    expect(await dashboard.sync(), isA<Ok<void, String>>());
    expect(await auth.getToken(), isNot('expired'));
    final secondRefresh = await _storage.read(key: 'widgetly_refresh_token');
    expect(secondRefresh, isNot(firstRefresh));

    // Logout removes the token and the cached data
    await tap(tester, find.byKey(const Key('open_settings')));
    await tap(tester, find.byKey(const Key('logout')));
    await pumpUntil(tester, find.byType(LoginPage));
    expect(await auth.getToken(), isNull);

    // and ends the session on the backend: the refresh token is dead.
    // Only one try, because a second use would count as reuse anyway.
    await tester.pump(const Duration(seconds: 1));
    final reuse = await http.post(
      Uri.parse('${AppConfig.fromEnvironment().apiBaseUrl}/auth/refresh'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refresh_token': secondRefresh}),
    );
    expect(reuse.statusCode, 401);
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
    await pumpUntil(tester, find.text('30g of 200g'));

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

    // The next user on this device gets their own dashboard: nothing of the
    // previous user's is shown or synced into the new account
    await tap(tester, find.byKey(const Key('login_toggle')));
    await tester.enterText(find.byKey(const Key('login_name')), 'Next');
    await submitLogin(tester, _password, email: _nextEmail);
    await pumpUntil(tester, find.text('0g of 150g'));
    expect(find.text('30g of 200g'), findsNothing);
    final next = restarted.read(dashboardWidgetsProvider.notifier);
    expect(await next.sync(), isA<Ok<void, String>>());
    final nextIds = [
      for (final w
          in restarted.read(dashboardWidgetsProvider).requireValue.widgets)
        w.id,
    ];
    expect(nextIds, hasLength(2));
    expect(nextIds, isNot(contains(protein.id)));
    expect(nextIds, isNot(contains(weather.id)));

    // Deleting the account needs the password; afterwards login fails
    await tap(tester, find.byKey(const Key('open_settings')));
    await tap(tester, find.byKey(const Key('delete_account')));
    await tester.enterText(
      find.byKey(const Key('delete_account_password')),
      'wrong-password',
    );
    await tap(tester, find.byKey(const Key('delete_account_confirm')));
    await pumpUntil(tester, find.text('Wrong password'));
    await tester.enterText(
      find.byKey(const Key('delete_account_password')),
      _password,
    );
    await tap(tester, find.byKey(const Key('delete_account_confirm')));
    await pumpUntil(tester, find.byType(LoginPage));
    expect(await restarted.read(authServiceProvider).getToken(), isNull);
    await submitLogin(tester, _password, email: _nextEmail);
    await pumpUntil(tester, find.text('Wrong email or password'));

    // Only the deleted user's dashboard is gone; the first user's stays
    expect(
      prefs.getKeys().where((key) => key.startsWith('dashboard_widgets.user.')),
      hasLength(1),
    );
  }, timeout: const Timeout(Duration(minutes: 3)));
}
