import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/core/services/http_client.dart';

/// http.Client wrapper that adds the Bearer token from AuthService and logs
/// the user out when the backend rejects that token (401).
/// Does not close the inner client, because others use it too.
class AuthClient extends http.BaseClient {
  final AuthService _authService;
  final http.Client _inner;

  AuthClient(this._authService, {required this._inner});

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final token = await _authService.getToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    final response = await _inner.send(request);

    // Compare tokens: a late 401 for an old token must not end a new session.
    if (response.statusCode == 401 &&
        token != null &&
        token == await _authService.getToken()) {
      await _authService.logout();
    }
    return response;
  }
}

/// Shared client for all authenticated backend requests.
final authClientProvider = Provider<AuthClient>((ref) {
  return AuthClient(
    ref.watch(authServiceProvider),
    inner: ref.watch(httpClientProvider),
  );
});
