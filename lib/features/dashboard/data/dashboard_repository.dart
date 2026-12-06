import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:widgetly/features/dashboard/data/dashboard_owner.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';

/// Stores the widgets on the user's dashboard.
abstract interface class DashboardRepository {
  /// Returns null if nothing has been saved yet.
  Future<List<WidgetInstance>?> load();

  Future<void> save(List<WidgetInstance> widgets);
}

/// Stores the dashboard on the device, separately for each [owner].
class LocalDashboardRepository implements DashboardRepository {
  LocalDashboardRepository({this.owner = DashboardOwner.nobody});

  static const _key = 'dashboard_widgets';

  final DashboardOwner owner;

  @override
  Future<List<WidgetInstance>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final json = await owner.read(prefs, _key);
    if (json == null) return null;
    return [
      for (final item in jsonDecode(json) as List)
        WidgetInstance.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  @override
  Future<void> save(List<WidgetInstance> widgets) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode([for (final widget in widgets) widget.toJson()]);
    await prefs.setString(owner.keyFor(_key), json);
  }

  /// Forget the owner's dashboard (account deleted).
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(owner.keyFor(_key));
  }
}

/// The dashboard of the current [DashboardOwner]. The notifier waits for
/// [dashboardOwnerProvider] before it reads this.
final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => LocalDashboardRepository(
    owner: ref.watch(dashboardOwnerProvider).value ?? DashboardOwner.nobody,
  ),
);
