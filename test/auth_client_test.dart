import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:widgetly/core/services/auth_client.dart';

import 'test_helpers.dart';

const _tokenKey = 'widgetly_access_token';
const _refreshKey = 'widgetly_refresh_token';
const _expiresKey = 'widgetly_access_expires_at';
final _url = Uri.parse('http://example.com/api/widgets');
const _storage = FlutterSecureStorage();

/// Fake backend: /auth/refresh answers with [refreshStatus]; every other
/// request is allowed only with the token "new".
class _Backend {
  _Backend({this.refreshStatus = 200, this.refreshError});

  final int refreshStatus;
  final Exception? refreshError;
  final refreshBodies = <Map<String, dynamic>>[];
  final logoutBodies = <Map<String, dynamic>>[];
  final apiTokens = <String?>[];
  Completer<void>? holdRefresh;

  late final client = MockClient((request) async {
    if (request.url.path.endsWith('/auth/refresh')) {
      refreshBodies.add(jsonDecode(request.body) as Map<String, dynamic>);
      await holdRefresh?.future;
      if (refreshError != null) throw refreshError!;
      return http.Response(
        jsonEncode({
          'access_token': 'new',
          'refresh_token': 'r2',
          'token_type': 'bearer',
          'expires_in': 1800,
        }),
        refreshStatus,
      );
    }
    if (request.url.path.endsWith('/auth/logout')) {
      logoutBodies.add(jsonDecode(request.body) as Map<String, dynamic>);
      return http.Response('{}', 200);
    }
    final token = request.headers['Authorization'];
    apiTokens.add(token);
    return http.Response(request.body, token == 'Bearer new' ? 200 : 401);
  });
}

void main() {
  test('sends the token and keeps it on success', () async {
    FlutterSecureStorage.setMockInitialValues({_tokenKey: 'abc'});
    final auth = createAuthService();
    String? header;
    final client = AuthClient(auth, inner: MockClient((request) async {
      header = request.headers['Authorization'];
      return http.Response('', 200);
    }));

    await client.get(_url);

    expect(header, 'Bearer abc');
    expect(await auth.getToken(), 'abc');
  });

  test('a 401 without refresh token logs out, clears data, then notifies',
      () async {
    FlutterSecureStorage.setMockInitialValues({_tokenKey: 'expired'});
    final events = <String>[];
    final auth = createAuthService(onLogout: () async => events.add('cleared'))
      ..addListener(() => events.add('notified'));
    final client = AuthClient(
      auth,
      inner: MockClient((_) async => http.Response('', 401)),
    );

    final response = await client.get(_url);

    expect(response.statusCode, 401);
    expect(await auth.getToken(), isNull);
    expect(events, ['cleared', 'notified']);
  });

  test('a late 401 for an old token keeps the new session', () async {
    FlutterSecureStorage.setMockInitialValues({_tokenKey: 'old'});
    final auth = createAuthService();
    final client = AuthClient(auth, inner: MockClient((_) async {
      // The user logs in again while the request is running
      FlutterSecureStorage.setMockInitialValues({_tokenKey: 'new'});
      return http.Response('', 401);
    }));

    await client.get(_url);

    expect(await auth.getToken(), 'new');
  });

  test('a 401 refreshes once and sends the request again', () async {
    FlutterSecureStorage.setMockInitialValues(
        {_tokenKey: 'old', _refreshKey: 'r1'});
    final backend = _Backend();
    final auth = createAuthService(client: backend.client);
    final client = AuthClient(auth, inner: backend.client);

    final response = await client.post(_url, body: 'payload');

    expect(response.statusCode, 200);
    expect(response.body, 'payload'); // the body was sent again
    expect(backend.refreshBodies, [
      {'refresh_token': 'r1'}
    ]);
    expect(backend.apiTokens, ['Bearer old', 'Bearer new']);
    expect(await auth.getToken(), 'new');
    expect(await _storage.read(key: _refreshKey), 'r2');
  });

  test('the new refresh token is stored before the new access token', () async {
    // If the app stops between the two writes, the stored refresh token
    // must be the new one: the old one is used up on the server (R2-L3)
    final writes = _RecordingMap({_tokenKey: 'old', _refreshKey: 'r1'});
    FlutterSecureStorage.setMockInitialValues(writes);
    final backend = _Backend();
    final auth = createAuthService(client: backend.client);

    await AuthClient(auth, inner: backend.client).get(_url);

    expect(writes.keys, containsAll([_tokenKey, _refreshKey, _expiresKey]));
    expect(writes.order, [_refreshKey, _tokenKey, _expiresKey]);
  });

  test('parallel 401s share a single refresh', () async {
    FlutterSecureStorage.setMockInitialValues(
        {_tokenKey: 'old', _refreshKey: 'r1'});
    final backend = _Backend()..holdRefresh = Completer<void>();
    final auth = createAuthService(client: backend.client);
    final client = AuthClient(auth, inner: backend.client);

    final requests = [client.get(_url), client.get(_url), client.get(_url)];
    await Future<void>.delayed(Duration.zero);
    backend.holdRefresh!.complete();
    final responses = await Future.wait(requests);

    expect(responses.map((r) => r.statusCode), [200, 200, 200]);
    expect(backend.refreshBodies, hasLength(1));
  });

  test('a rejected refresh logs out and does not retry', () async {
    FlutterSecureStorage.setMockInitialValues(
        {_tokenKey: 'old', _refreshKey: 'r1'});
    final backend = _Backend(refreshStatus: 401);
    var loggedOut = false;
    final auth = createAuthService(
      client: backend.client,
      onLogout: () async => loggedOut = true,
    );
    final client = AuthClient(auth, inner: backend.client);

    final response = await client.get(_url);

    expect(response.statusCode, 401);
    expect(loggedOut, isTrue);
    expect(backend.apiTokens, ['Bearer old']);
    expect(backend.refreshBodies, hasLength(1));
    // The rejected token is not sent to /auth/logout either
    expect(backend.logoutBodies, isEmpty);
    expect(await _storage.read(key: _refreshKey), isNull);
  });

  test('offline during the refresh keeps the session', () async {
    FlutterSecureStorage.setMockInitialValues(
        {_tokenKey: 'old', _refreshKey: 'r1'});
    final backend = _Backend(refreshError: http.ClientException('offline'));
    final auth = createAuthService(client: backend.client);
    final client = AuthClient(auth, inner: backend.client);

    final response = await client.get(_url);

    expect(response.statusCode, 401);
    expect(await auth.getToken(), 'old');
    expect(await _storage.read(key: _refreshKey), 'r1');
  });

  test('refreshes shortly before expiry, without a 401 first', () async {
    final now = DateTime(2026, 12, 6, 12);
    FlutterSecureStorage.setMockInitialValues({
      _tokenKey: 'old',
      _refreshKey: 'r1',
      _expiresKey:
          '${now.add(const Duration(seconds: 30)).millisecondsSinceEpoch}',
    });
    final backend = _Backend();
    final auth = createAuthService(client: backend.client, clock: () => now);
    final client = AuthClient(auth, inner: backend.client);

    final response = await client.get(_url);

    expect(response.statusCode, 200);
    expect(backend.apiTokens, ['Bearer new']);
    expect(backend.refreshBodies, hasLength(1));
    expect(
      await _storage.read(key: _expiresKey),
      '${now.add(const Duration(minutes: 30)).millisecondsSinceEpoch}',
    );
  });

  test('a token that is still valid for long is not refreshed', () async {
    final now = DateTime(2026, 12, 6, 12);
    FlutterSecureStorage.setMockInitialValues({
      _tokenKey: 'new',
      _refreshKey: 'r1',
      _expiresKey:
          '${now.add(const Duration(minutes: 10)).millisecondsSinceEpoch}',
    });
    final backend = _Backend();
    final auth = createAuthService(client: backend.client, clock: () => now);

    await AuthClient(auth, inner: backend.client).get(_url);

    expect(backend.refreshBodies, isEmpty);
  });

  test('login stores both tokens, logout ends the session on the backend',
      () async {
    FlutterSecureStorage.setMockInitialValues({});
    final logouts = <Object?>[];
    final auth = createAuthService(client: MockClient((request) async {
      if (request.url.path.endsWith('/auth/login')) {
        return http.Response(
          jsonEncode({
            'access_token': 'a1',
            'refresh_token': 'r1',
            'expires_in': 1800,
          }),
          200,
        );
      }
      logouts.add(jsonDecode(request.body));
      return http.Response('{}', 200);
    }));

    await auth.login(email: 'a@example.com', password: 'secret');
    expect(await auth.getToken(), 'a1');
    expect(await _storage.read(key: _refreshKey), 'r1');

    await auth.logout();
    expect(await auth.getToken(), isNull);
    expect(await _storage.read(key: _refreshKey), isNull);
    expect(logouts, [
      {'refresh_token': 'r1'}
    ]);
  });

  test('logout works offline', () async {
    FlutterSecureStorage.setMockInitialValues(
        {_tokenKey: 'a1', _refreshKey: 'r1'});
    final auth = createAuthService(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );

    await auth.logout();

    expect(await auth.getToken(), isNull);
  });
}

/// A map that remembers in which order keys were written.
class _RecordingMap extends MapBase<String, String> {
  _RecordingMap(Map<String, String> initial) : _values = {...initial};

  final Map<String, String> _values;
  final order = <String>[];

  @override
  String? operator [](Object? key) => _values[key];

  @override
  void operator []=(String key, String value) {
    order.add(key);
    _values[key] = value;
  }

  @override
  void clear() => _values.clear();

  @override
  Iterable<String> get keys => _values.keys;

  @override
  String? remove(Object? key) => _values.remove(key);
}
