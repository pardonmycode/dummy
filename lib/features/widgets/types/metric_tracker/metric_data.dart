import 'package:flutter/foundation.dart';

/// Data of a metric tracker. Its JSON keys depend on the tracker
/// (MetricTrackerWidget.valueKey and goalKey), so the widget parses it.
@immutable
class MetricData {
  const MetricData({this.value = 0, this.goal, this.activities = const []});

  final double value;

  /// Null: the tracker's default goal.
  final double? goal;
  final List<MetricActivity> activities;
}

/// One activity that added to the metric today.
@immutable
class MetricActivity {
  const MetricActivity({this.name, this.value = 0, this.time = ''});

  final String? name;
  final double value;
  final String time;
}
