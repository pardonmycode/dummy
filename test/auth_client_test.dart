import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:widgetly/core/services/auth_client.dart';
import 'package:widgetly/core/services/auth_service.dart';

const _tokenKey = 'widgetly_access_token';
final _url = Uri.parse('http://example.com');

void main() {
  test('sends the token and keeps it on success', () async {
    FlutterSecureStorage.setMockInitialValues({_tokenKey: 'abc'});
    final auth = AuthService();
    String? header;
    final client = AuthClient(auth, inner: MockClient((request) async {
      header = request.headers['Authorization'];
      return http.Response('', 200);
    }));

    await client.get(_url);

    expect(header, 'Bearer abc');
    expect(await auth.getToken(), 'abc');
  });

  test('a 401 logs out, clears data and then notifies the router', () async {
    FlutterSecureStorage.setMockInitialValues({_tokenKey: 'expired'});
    final events = <String>[];
    final auth = AuthService(onLogout: () async => events.add('cleared'))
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
    final auth = AuthService();
    final client = AuthClient(auth, inner: MockClient((_) async {
      // The user logs in again while the request is running
      FlutterSecureStorage.setMockInitialValues({_tokenKey: 'new'});
      return http.Response('', 401);
    }));

    await client.get(_url);

    expect(await auth.getToken(), 'new');
  });
}
