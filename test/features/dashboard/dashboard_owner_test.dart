import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/core/models/result.dart';
import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/data/dashboard_owner.dart';
import 'package:widgetly/features/dashboard/data/dashboard_sync_service.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/widgets/core/widget_type_ids.dart';

import '../../test_helpers.dart';

/// Logs in user "1" for a@example.com and user "2" for b@example.com.
AuthService _auth() => createAuthService(
  client: MockClient((request) async {
    if (request.url.path.endsWith('/auth/login')) {
      final email = (jsonDecode(request.body) as Map)['email'] as String;
      final id = email.startsWith('a') ? '1' : '2';
      return http.Response(
        jsonEncode({
          'access_token': jwtFor(id),
          'refresh_token': 'refresh-$id',
          'expires_in': 1800,
        }),
        200,
      );
    }
    return http.Response('{}', 200); // logout
  }),
);

/// Lets the queued saves and the reload after a login or logout finish.
Future<void> _settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late AuthService auth;
  late ProviderContainer container;

  /// Starts the app with the backend; [server] answers the syncs.
  void start({http.Client? server}) {
    container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(useApi: true, apiBaseUrl: 'http://example.com/api'),
        ),
        authServiceProvider.overrideWithValue(auth),
        if (server != null)
          dashboardSyncServiceProvider.overrideWithValue(
            DashboardSyncService(
              baseUrl: 'http://example.com/api',
              client: server,
            ),
          ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(dashboardWidgetsProvider, (_, _) {});
  }

  Future<List<WidgetInstance>> widgets() async {
    await _settle();
    return (await container.read(dashboardWidgetsProvider.future)).widgets;
  }

  Future<void> login(String email) async {
    await auth.login(email: email, password: 'secret');
    await _settle();
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    auth = _auth();
  });

  test('the user ID comes from the access token', () {
    expect(AuthService.userIdFromToken(jwtFor('42')), '42');
    expect(AuthService.userIdFromToken('abc'), isNull);
    expect(AuthService.userIdFromToken('a.not base64!.c'), isNull);
  });

  test('the next user on the device does not get the dashboard', () async {
    start();
    await login('a@example.com');
    final notifier = container.read(dashboardWidgetsProvider.notifier);
    notifier.addWidget(WidgetTypeIds.tasks);
    final ofA = await widgets();
    expect(ofA.map((w) => w.widgetType), contains(WidgetTypeIds.tasks));

    await auth.logout();
    await login('b@example.com');
    final ofB = await widgets();

    // Fresh default widgets, nothing of A's (so the sync cannot upload them)
    expect(ofB.map((w) => w.widgetType), isNot(contains(WidgetTypeIds.tasks)));
    expect(
      ofB.map((w) => w.id).toSet().intersection(ofA.map((w) => w.id).toSet()),
      isEmpty,
    );
    expect(
      container
          .read(dashboardWidgetsProvider.notifier)
          .syncMetadata
          .provisional,
      ofB.map((w) => w.id).toSet(),
    );

    // A gets their dashboard back, with the change that was not synced yet
    await auth.logout();
    await login('a@example.com');
    expect((await widgets()).map((w) => w.id), ofA.map((w) => w.id));
  });

  test('a sync answered after the logout changes nothing', () async {
    final answer = Completer<http.Response>();
    start(server: MockClient((_) => answer.future));
    await login('a@example.com');
    final ofA = await widgets();
    final syncing = container.read(dashboardWidgetsProvider.notifier).sync();

    await auth.logout();
    await _settle();
    final fromServer = WidgetInstance.create(widgetType: WidgetTypeIds.tasks);
    answer.complete(
      http.Response(
        jsonEncode({
          'dashboards': [
            {
              'sync_key': 'default',
              'widgets': [
                {...fromServer.toJson(), 'updatedAt': '2026-12-06T12:00:00Z'},
              ],
            },
          ],
        }),
        200,
      ),
    );

    expect(await syncing, isA<Err<void, String>>());
    expect((await widgets()).map((w) => w.id), isNot(contains(fromServer.id)));
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      expect(prefs.getString(key), isNot(contains(fromServer.id)), reason: key);
    }
    await login('a@example.com');
    expect((await widgets()).map((w) => w.id), ofA.map((w) => w.id));
  });

  test('a change while the dashboard loads does not overwrite it', () async {
    final saved = jsonEncode([
      WidgetInstance.create(widgetType: WidgetTypeIds.tasks).toJson(),
    ]);
    SharedPreferences.setMockInitialValues({'dashboard_widgets': saved});
    container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(dashboardWidgetsProvider.notifier);
    notifier.addWidget(WidgetTypeIds.weather);
    expect(await notifier.sync(), isA<Err<void, String>>());

    expect(await widgets(), hasLength(1));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('dashboard_widgets'), saved);
  });

  test(
    'the user logged in during the update keeps the old dashboard',
    () async {
      final tasks = WidgetInstance.create(widgetType: WidgetTypeIds.tasks);
      SharedPreferences.setMockInitialValues({
        'dashboard_widgets': jsonEncode([tasks.toJson()]),
        'dashboard_sync_meta': '{}',
      });
      FlutterSecureStorage.setMockInitialValues({
        'widgetly_access_token': jwtFor('7'),
      });
      start();

      expect((await widgets()).map((w) => w.id), [tasks.id]);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), {
        'dashboard_widgets.user.7',
        'dashboard_sync_meta.user.7',
      });
    },
  );

  test('someone who logs in after the update does not get it', () async {
    final tasks = WidgetInstance.create(widgetType: WidgetTypeIds.tasks);
    SharedPreferences.setMockInitialValues({
      'dashboard_widgets': jsonEncode([tasks.toJson()]),
    });
    start();

    await login('b@example.com');

    expect((await widgets()).map((w) => w.id), isNot(contains(tasks.id)));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('dashboard_widgets'), isNotNull);
  });

  test('without the backend the dashboard stays where it was', () async {
    final tasks = WidgetInstance.create(widgetType: WidgetTypeIds.tasks);
    SharedPreferences.setMockInitialValues({
      'dashboard_widgets': jsonEncode([tasks.toJson()]),
    });
    container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(useApi: false, apiBaseUrl: ''),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(
      await container.read(dashboardOwnerProvider.future),
      DashboardOwner.nobody,
    );
    expect(
      (await container.read(dashboardWidgetsProvider.future)).widgets
          .map((w) => w.id),
      [tasks.id],
    );
  });
}
