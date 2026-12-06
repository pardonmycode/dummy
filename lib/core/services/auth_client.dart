import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/core/services/http_client.dart';

/// http.Client wrapper that adds the Bearer token from AuthService.
///
/// Shortly before the access token expires it is refreshed first. When the
/// backend still answers 401, the client refreshes once and sends the
/// request again. Only when the backend rejects the refresh token is the
/// user logged out.
/// Does not close the inner client, because others use it too.
class AuthClient extends http.BaseClient {
  final AuthService _authService;
  final http.Client _inner;

  AuthClient(this._authService, {required this._inner});

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    // A request can be sent only once, so keep a copy for the retry
    final retry = _copy(request);
    final token = await _authService.tokenForRequest();
    final response = await _sendWith(request, token);
    if (response.statusCode != 401 || token == null) return response;

    final result = await _authService.refreshAfter(token);
    if (result == RefreshResult.rejected) {
      // Compare tokens: a late 401 for an old token must not end a new session.
      if (token == await _authService.getToken()) {
        await _authService.logout();
      }
      return response;
    }
    final newToken = await _authService.getToken();
    if (result == RefreshResult.failed || retry == null || newToken == null) {
      return response;
    }
    await response.stream.drain<void>();
    return _sendWith(retry, newToken);
  }

  Future<http.StreamedResponse> _sendWith(
    http.BaseRequest request,
    String? token,
  ) {
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    return _inner.send(request);
  }

  /// Copy of a plain request; streamed and multipart ones cannot be copied.
  static http.Request? _copy(http.BaseRequest request) {
    if (request is! http.Request) return null;
    return http.Request(request.method, request.url)
      ..headers.addAll(request.headers)
      ..bodyBytes = request.bodyBytes
      ..followRedirects = request.followRedirects
      ..maxRedirects = request.maxRedirects
      ..persistentConnection = request.persistentConnection;
  }
}

/// Shared client for all authenticated backend requests.
final authClientProvider = Provider<AuthClient>((ref) {
  return AuthClient(
    ref.watch(authServiceProvider),
    inner: ref.watch(httpClientProvider),
  );
});
