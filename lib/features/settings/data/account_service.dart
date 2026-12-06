import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/core/models/result.dart';
import 'package:widgetly/core/services/auth_client.dart';
import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/features/dashboard/data/dashboard_owner.dart';
import 'package:widgetly/features/dashboard/data/dashboard_repository.dart';
import 'package:widgetly/features/dashboard/data/sync_metadata.dart';

/// Why deleting the account failed.
sealed class DeleteAccountError {
  const DeleteAccountError();
}

final class WrongPassword extends DeleteAccountError {
  const WrongPassword();
}

final class DeleteFailed extends DeleteAccountError {
  const DeleteFailed(this.reason);
  final String reason;
}

/// Deletes the account on the backend (with all its data, see
/// backend/app/account.py), then the user's data on this device.
class AccountService {
  static const _timeout = Duration(seconds: 15);

  AccountService({
    required this._baseUrl,
    required this._client,
    required this._auth,
    required this._clearLocalData,
  });

  final String _baseUrl;
  final http.Client _client;
  final AuthService _auth;
  final Future<void> Function() _clearLocalData;

  /// The backend asks for the password again, so a stolen phone with an
  /// open session cannot delete the account.
  Future<Result<void, DeleteAccountError>> deleteAccount(
    String password,
  ) async {
    final request = http.Request('DELETE', Uri.parse('$_baseUrl/auth/me'))
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode({'password': password});
    final http.Response response;
    try {
      response = await http.Response.fromStream(await _client.send(request))
          .timeout(_timeout);
    } on TimeoutException {
      return const Err(DeleteFailed('Request timed out'));
    } on http.ClientException {
      return const Err(DeleteFailed('No network connection'));
    }
    if (response.statusCode == 403) return const Err(WrongPassword());
    if (response.statusCode != 200) {
      return Err(DeleteFailed('Server returned ${response.statusCode}'));
    }
    await _clearLocalData();
    await _auth.logout();
    return const Ok(null);
  }
}

final accountServiceProvider = Provider<AccountService>((ref) {
  return AccountService(
    baseUrl: ref.watch(appConfigProvider).apiBaseUrl,
    client: ref.watch(authClientProvider),
    auth: ref.watch(authServiceProvider),
    // Only the deleted user's dashboard; other users' stay on the device
    clearLocalData: () async {
      final owner = await ref.read(dashboardOwnerProvider.future);
      await LocalDashboardRepository(owner: owner).clear();
      await SyncMetadataStore(owner: owner).clear();
    },
  );
});
