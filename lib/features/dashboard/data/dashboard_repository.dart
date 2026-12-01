import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:widgetly/features/widgets/framework/widget_instance.dart';

/// Stores the widgets on the user's dashboard.
abstract interface class DashboardRepository {
  /// Returns null if nothing has been saved yet.
  Future<List<WidgetInstance>?> load();

  Future<void> save(List<WidgetInstance> widgets);
}

/// Stores the dashboard on the device.
class LocalDashboardRepository implements DashboardRepository {
  static const _key = 'dashboard_widgets';

  @override
  Future<List<WidgetInstance>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_key);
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
    await prefs.setString(_key, json);
  }
}

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => LocalDashboardRepository(),
);
