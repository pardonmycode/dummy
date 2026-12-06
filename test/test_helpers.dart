import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/generated/app_localizations.dart';

/// Centralized test setup and teardown for all tests.
/// Usage:
///   setUp(() => setupTestEnvironment());
///   tearDown(() => teardownTestEnvironment());
Future<void> setupTestEnvironment() async {
  SharedPreferences.setMockInitialValues({});
}

Future<void> teardownTestEnvironment() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  } catch (e) {
    // Ignore cleanup errors in tests
  }
}

/// AuthService for tests. Without [client] it must send no requests.
AuthService createAuthService({
  Future<void> Function()? onLogout,
  http.Client? client,
  DateTime Function()? clock,
}) {
  return AuthService(
    baseUrl: 'http://example.com/api',
    client: client ?? MockClient((request) async => fail('Unexpected $request')),
    onLogout: onLogout,
    clock: clock,
  );
}

/// An access token for [userId], like the backend issues (unsigned here).
String jwtFor(String userId) {
  String part(Map<String, Object> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${part({'alg': 'HS256'})}.${part({'sub': userId})}.signature';
}

/// Pump a widget with all required localization delegates and test binding setup.
/// This is the standard way to pump widgets in Widgetly tests.
Future<void> pumpApp(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        fl.GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en')],
      home: Scaffold(body: widget),
    ),
  );
}
