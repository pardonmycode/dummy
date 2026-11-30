import 'package:http/http.dart' as http;
import 'package:widgetly/core/services/auth_service.dart';

/// http.Client wrapper that automatically adds the Authorization header
/// with the Bearer token from AuthService.
class AuthClient extends http.BaseClient {
  final AuthService _authService;
  final http.Client _inner;

  AuthClient(this._authService, {http.Client? inner})
      : _inner = inner ?? http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    // Add Authorization header if we have a token
    final token = await _authService.getToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
  }
}