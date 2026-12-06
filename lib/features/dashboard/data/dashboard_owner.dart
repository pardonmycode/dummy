import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/core/services/auth_service.dart';

/// Whose dashboard is stored and shown. Each user's dashboard is kept
/// separately on the device, so the next user who logs in on the same
/// device neither sees it nor syncs it into their own account.
@immutable
class DashboardOwner {
  const DashboardOwner(this.userId, {this.restoredSession = false});

  /// Nobody logged in, or the app runs without the backend.
  static const nobody = DashboardOwner(null);

  final String? userId;

  /// The session was already there when the app started (no login in this
  /// app run), so this user was logged in when the app was updated.
  final bool restoredSession;

  /// Only the user who was logged in during the update takes over the
  /// dashboard stored before dashboards were kept per user. Someone who
  /// logs in later may be a different person.
  bool get adoptsSharedData => userId != null && restoredSession;

  /// The storage key for [base] of this owner.
  String keyFor(String base) => userId == null ? base : '$base.user.$userId';

  /// The stored value of [base] for this owner. Moves the value stored
  /// before dashboards were kept per user over to it, see
  /// [adoptsSharedData].
  Future<String?> read(SharedPreferences prefs, String base) async {
    final own = prefs.getString(keyFor(base));
    if (own != null || !adoptsSharedData) return own;
    final shared = prefs.getString(base);
    if (shared != null) {
      await prefs.setString(keyFor(base), shared);
      await prefs.remove(base);
    }
    return shared;
  }

  @override
  bool operator ==(Object other) =>
      other is DashboardOwner &&
      other.userId == userId &&
      other.restoredSession == restoredSession;

  @override
  int get hashCode => Object.hash(userId, restoredSession);

  @override
  String toString() => 'DashboardOwner($userId, restored: $restoredSession)';
}

/// The current [DashboardOwner]. Updates after every login and logout, and
/// the dashboard reloads with it.
final dashboardOwnerProvider = FutureProvider<DashboardOwner>((ref) async {
  if (!ref.watch(appConfigProvider).useApi) return DashboardOwner.nobody;
  final auth = ref.watch(authServiceProvider);
  void changed() => ref.invalidateSelf();
  auth.addListener(changed);
  ref.onDispose(() => auth.removeListener(changed));
  try {
    return DashboardOwner(
      await auth.userId(),
      restoredSession: !auth.loggedInThisRun,
    );
  } on Object catch (e) {
    debugPrint('[Dashboard] User unknown, using the shared dashboard: $e');
    return DashboardOwner.nobody;
  }
});
