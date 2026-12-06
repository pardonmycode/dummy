import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/core/models/result.dart';
import 'package:widgetly/core/services/auth_client.dart';
import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/features/settings/data/account_service.dart';
import 'package:widgetly/features/settings/ui/settings_page.dart';
import 'package:widgetly/generated/app_localizations.dart';

import '../../test_helpers.dart';

const _tokenKey = 'widgetly_access_token';

void main() {
  late List<http.Request> requests;
  late int status;
  late bool cleared;
  late AuthService auth;
  late AccountService service;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({_tokenKey: 'abc'});
    SharedPreferences.setMockInitialValues({'dashboard_widgets': '[]'});
    requests = [];
    status = 200;
    cleared = false;
    auth = createAuthService();
    service = AccountService(
      baseUrl: 'http://example.com/api',
      client: AuthClient(
        auth,
        inner: MockClient((request) async {
          requests.add(request);
          return http.Response('{}', status);
        }),
      ),
      auth: auth,
      clearLocalData: () async => cleared = true,
    );
  });

  group('AccountService', () {
    test(
      'deletes on the backend, then the local data and the session',
      () async {
        final result = await service.deleteAccount('geheim');

        expect(result, isA<Ok<void, DeleteAccountError>>());
        expect(requests.single.method, 'DELETE');
        expect(requests.single.url.path, '/api/auth/me');
        expect(requests.single.headers['Authorization'], 'Bearer abc');
        expect(jsonDecode(requests.single.body), {'password': 'geheim'});
        expect(cleared, isTrue);
        expect(await auth.getToken(), isNull);
      },
    );

    test('a wrong password keeps everything', () async {
      status = 403;
      final result = await service.deleteAccount('falsch');

      expect((result as Err).error, isA<WrongPassword>());
      expect(cleared, isFalse);
      expect(await auth.getToken(), 'abc');
    });

    test('a server error or no network keeps everything', () async {
      status = 500;
      expect(
        ((await service.deleteAccount('x')) as Err).error,
        isA<DeleteFailed>(),
      );
      final offline = AccountService(
        baseUrl: 'http://example.com/api',
        client: MockClient((_) async => throw http.ClientException('offline')),
        auth: auth,
        clearLocalData: () async => cleared = true,
      );
      expect(
        ((await offline.deleteAccount('x')) as Err).error,
        isA<DeleteFailed>(),
      );
      expect(cleared, isFalse);
      expect(await auth.getToken(), 'abc');
    });

    /// Deletes the account with the cleanup the app uses.
    Future<void> deleteWithRealCleanup() async {
      final container = ProviderContainer(
        overrides: [
          appConfigProvider.overrideWithValue(
            const AppConfig(useApi: true, apiBaseUrl: 'http://example.com/api'),
          ),
          authServiceProvider.overrideWithValue(auth),
          authClientProvider.overrideWithValue(
            AuthClient(
              auth,
              inner: MockClient((_) async => http.Response('{}', 200)),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(accountServiceProvider).deleteAccount('geheim');
    }

    test('the real cleanup removes the dashboard and its sync data', () async {
      SharedPreferences.setMockInitialValues({
        'dashboard_widgets': '[]',
        'dashboard_sync_meta': '{}',
        'other': 'bleibt',
      });

      await deleteWithRealCleanup();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), {'other'});
    });

    test('the cleanup leaves the dashboards of other users alone', () async {
      FlutterSecureStorage.setMockInitialValues({_tokenKey: jwtFor('5')});
      SharedPreferences.setMockInitialValues({
        'dashboard_widgets.user.5': '[]',
        'dashboard_sync_meta.user.5': '{}',
        'dashboard_widgets.user.6': '[]',
        'dashboard_sync_meta.user.6': '{}',
      });

      await deleteWithRealCleanup();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), {
        'dashboard_widgets.user.6',
        'dashboard_sync_meta.user.6',
      });
    });
  });

  group('settings page', () {
    Future<void> pumpSettings(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appConfigProvider.overrideWithValue(
              const AppConfig(
                useApi: true,
                apiBaseUrl: 'http://example.com/api',
              ),
            ),
            accountServiceProvider.overrideWithValue(service),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: [Locale('en')],
            home: SettingsPage(),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('delete_account')));
      await tester.pumpAndSettle();
    }

    testWidgets('a wrong password is shown in the dialog', (tester) async {
      status = 403;
      await pumpSettings(tester);
      await tester.enterText(
        find.byKey(const Key('delete_account_password')),
        'falsch',
      );
      await tester.tap(find.byKey(const Key('delete_account_confirm')));
      await tester.pumpAndSettle();

      expect(find.text('Wrong password'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('the right password deletes and closes the dialog', (
      tester,
    ) async {
      await pumpSettings(tester);
      await tester.enterText(
        find.byKey(const Key('delete_account_password')),
        'geheim',
      );
      await tester.tap(find.byKey(const Key('delete_account_confirm')));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(cleared, isTrue);
      expect(await auth.getToken(), isNull);
    });

    testWidgets('cancel deletes nothing', (tester) async {
      await pumpSettings(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(requests, isEmpty);
    });

    // The logout notifies the router before the backend logout answers.
    // If that answer comes after the router has replaced the pages, the
    // dialog must not pop the login page.
    testWidgets('the dialog leaves the login page alone after the redirect', (
      tester,
    ) async {
      FlutterSecureStorage.setMockInitialValues({
        _tokenKey: 'abc',
        'widgetly_refresh_token': 'refresh',
      });
      final routerAuth = createAuthService(
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return http.Response('{}', 200);
        }),
      );
      // Like the app: the dashboard pushes the settings page
      final router = GoRouter(
        initialLocation: '/dashboard',
        refreshListenable: routerAuth,
        redirect: (context, state) async =>
            state.matchedLocation == '/login' ||
                await routerAuth.isAuthenticated()
            ? null
            : '/login',
        routes: [
          GoRoute(path: '/login', builder: (_, _) => const Text('login page')),
          GoRoute(
            path: '/dashboard',
            builder: (context, _) => TextButton(
              onPressed: () => context.push('/settings'),
              child: const Text('dashboard'),
            ),
          ),
          GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appConfigProvider.overrideWithValue(
              const AppConfig(
                useApi: true,
                apiBaseUrl: 'http://example.com/api',
              ),
            ),
            accountServiceProvider.overrideWithValue(
              AccountService(
                baseUrl: 'http://example.com/api',
                client: AuthClient(
                  routerAuth,
                  inner: MockClient((_) async => http.Response('{}', 200)),
                ),
                auth: routerAuth,
                clearLocalData: () async {},
              ),
            ),
          ],
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: const [Locale('en')],
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('dashboard'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete_account')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('delete_account_password')),
        'geheim',
      );
      await tester.tap(find.byKey(const Key('delete_account_confirm')));
      // The router shows the login page; the dialog is out of the
      // navigator but stays mounted (offstage) until the next frame
      await tester.pump();
      expect(find.text('login page'), findsOneWidget);
      expect(find.byType(AlertDialog, skipOffstage: false), findsOneWidget);

      // The backend logout answers before that frame
      await tester.binding.delayed(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.text('login page'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    });
  });
}
