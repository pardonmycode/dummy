import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/core/services/http_client.dart';
import 'package:widgetly/core/storage/widget_local_cache_provider.dart'
    show widgetLocalCacheProvider;

const _storage = FlutterSecureStorage();

/// Secure storage keys.
const _tokenKey = 'widgetly_access_token';
const _refreshKey = 'widgetly_refresh_token';
const _expiresKey = 'widgetly_access_expires_at';
const _timeout = Duration(seconds: 15);

/// Refresh this long before the access token expires.
const refreshMargin = Duration(minutes: 1);

/// Thrown when the backend rejects a login or registration.
class AuthException implements Exception {
  final int statusCode;

  const AuthException(this.statusCode);

  @override
  String toString() => 'AuthException: HTTP $statusCode';
}

/// Outcome of a token refresh.
enum RefreshResult {
  /// A new access token is stored.
  refreshed,

  /// The backend ended the session (or there is no refresh token).
  rejected,

  /// No answer (offline, timeout, server error). The session stays.
  failed,
}

/// Manages the access and refresh tokens, which are kept in secure storage
/// so the user stays logged in across app restarts.
///
/// The access token is short-lived. [refresh] swaps the refresh token for a
/// new pair; each refresh token works only once, so concurrent callers share
/// one refresh request.
///
/// Notifies listeners (the router) after every login and logout.
class AuthService extends ChangeNotifier {
  AuthService({
    required this._baseUrl,
    required this._client,
    this.onLogout,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final String _baseUrl;
  final http.Client _client;
  final DateTime Function() _clock;
  Future<RefreshResult>? _refreshing;

  /// Runs on logout, before listeners are notified.
  final Future<void> Function()? onLogout;

  /// Whether a token is stored. An invalid or expired token is removed by
  /// AuthClient as soon as the backend rejects it.
  Future<bool> isAuthenticated() async => await getToken() != null;

  /// Get the stored access token, or null if not logged in.
  Future<String?> getToken() => _storage.read(key: _tokenKey);

  /// The logged-in user's ID, or null if nobody is logged in.
  Future<String?> userId() async {
    final token = await getToken();
    return token == null ? null : userIdFromToken(token);
  }

  /// The `sub` claim of an access token. Not verified here; the backend
  /// checks every token. Null if [token] is no JWT.
  static String? userIdFromToken(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      final sub = payload is Map ? payload['sub'] : null;
      return sub == null ? null : '$sub';
    } on FormatException {
      return null;
    }
  }

  bool _loggedInThisRun = false;

  /// False while the session is the one restored from secure storage at
  /// startup, true after a login in this app run.
  bool get loggedInThisRun => _loggedInThisRun;

  /// The access token for the next request. Refreshes it first when it
  /// expires within [refreshMargin]; if that fails the old one is returned
  /// and the backend decides.
  Future<String?> tokenForRequest() async {
    final token = await getToken();
    if (token == null || !await _expiresSoon()) return token;
    await refresh();
    return getToken();
  }

  /// After a 401 for [staleToken]: refresh, unless another request already
  /// did (then the stored token differs and no request is sent).
  Future<RefreshResult> refreshAfter(String staleToken) async {
    final current = await getToken();
    if (current == null) return RefreshResult.rejected;
    if (current != staleToken) return RefreshResult.refreshed;
    return refresh();
  }

  /// Swap the refresh token for a new pair. Concurrent calls share one
  /// request, because the backend accepts each refresh token only once.
  Future<RefreshResult> refresh() {
    return _refreshing ??= _refresh().whenComplete(() => _refreshing = null);
  }

  Future<RefreshResult> _refresh() async {
    final used = await _storage.read(key: _refreshKey);
    if (used == null) return RefreshResult.rejected;
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$_baseUrl/auth/refresh'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'refresh_token': used}),
          )
          .timeout(_timeout);
    } on Exception {
      return RefreshResult.failed;
    }
    // Logged out or logged in again meanwhile: keep what is stored now
    if (await _storage.read(key: _refreshKey) != used) {
      return await getToken() != null
          ? RefreshResult.refreshed
          : RefreshResult.rejected;
    }
    if (response.statusCode == 200) {
      await _storeTokens(response.body);
      return RefreshResult.refreshed;
    }
    if (response.statusCode == 401 || response.statusCode == 422) {
      // Never send a rejected token again
      await _storage.delete(key: _refreshKey);
      return RefreshResult.rejected;
    }
    return RefreshResult.failed;
  }

  Future<bool> _expiresSoon() async {
    final raw = await _storage.read(key: _expiresKey);
    final expiresAt = raw == null ? null : int.tryParse(raw);
    if (expiresAt == null) return false;
    final margin = _clock().add(refreshMargin).millisecondsSinceEpoch;
    return margin >= expiresAt;
  }

  Future<void> _storeTokens(String body) async {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final refreshToken = json['refresh_token'] as String?;
    final expiresIn = json['expires_in'] as int?;
    // The new refresh token first: the old one is used up on the server.
    // If the app stops after this line, the old access token still works
    // until it expires, and the next refresh uses the new token (R2-L3).
    if (refreshToken == null) {
      await _storage.delete(key: _refreshKey);
    } else {
      await _storage.write(key: _refreshKey, value: refreshToken);
    }
    await _storage.write(key: _tokenKey, value: json['access_token'] as String);
    if (expiresIn == null) {
      await _storage.delete(key: _expiresKey);
    } else {
      final expiresAt = _clock().add(Duration(seconds: expiresIn));
      await _storage.write(
        key: _expiresKey,
        value: '${expiresAt.millisecondsSinceEpoch}',
      );
    }
  }

  Future<void> _clearTokens() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _expiresKey);
  }

  /// Log in and store the returned tokens.
  Future<void> login({required String email, required String password}) async {
    final response = await _post('login', {
      'email': email,
      'password': password,
    });
    await _storeTokens(response.body);
    _loggedInThisRun = true;
    notifyListeners();
  }

  /// Register a new user. Does not log in.
  Future<void> register({
    required String email,
    required String password,
    required String name,
  }) async {
    await _post('register', {
      'email': email,
      'password': password,
      'name': name,
    });
  }

  /// Delete the stored tokens and this user's cached data, then end the
  /// session on the backend too. Offline the local logout still happens.
  Future<void> logout() async {
    final refreshToken = await _storage.read(key: _refreshKey);
    await _clearTokens();
    await onLogout?.call();
    notifyListeners();
    if (refreshToken != null) {
      try {
        await _client
            .post(
              Uri.parse('$_baseUrl/auth/logout'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'refresh_token': refreshToken}),
            )
            .timeout(_timeout);
      } on Exception catch (e) {
        debugPrint('Logout on the backend failed: $e');
      }
    }
  }

  Future<http.Response> _post(String path, Map<String, String> body) async {
    final response = await _client
        .post(
          Uri.parse('$_baseUrl/auth/$path'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(_timeout);
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw AuthException(response.statusCode);
    }
    return response;
  }
}

/// Provider for the AuthService singleton.
final authServiceProvider = Provider<AuthService>((ref) {
  final cache = ref.watch(widgetLocalCacheProvider);
  final service = AuthService(
    baseUrl: ref.watch(appConfigProvider).apiBaseUrl,
    client: ref.watch(httpClientProvider),
    onLogout: cache.clearAll,
  );
  ref.onDispose(service.dispose);
  return service;
});
