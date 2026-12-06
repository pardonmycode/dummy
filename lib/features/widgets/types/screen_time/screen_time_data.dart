import 'package:freezed_annotation/freezed_annotation.dart';

part 'screen_time_data.freezed.dart';
part 'screen_time_data.g.dart';

/// Data of the screen time tracker: minutes today, goal in minutes, top apps.
@freezed
abstract class ScreenTimeData with _$ScreenTimeData {
  const factory ScreenTimeData({
    @Default(0) int total,
    @Default(480) int goal,
    @Default([]) List<AppUsage> apps,
  }) = _ScreenTimeData;

  factory ScreenTimeData.fromJson(Map<String, dynamic> json) => _$ScreenTimeDataFromJson(json);
}

/// One app and its minutes today.
@freezed
abstract class AppUsage with _$AppUsage {
  const factory AppUsage({
    String? name,
    @Default(0) int minutes,
  }) = _AppUsage;

  factory AppUsage.fromJson(Map<String, dynamic> json) => _$AppUsageFromJson(json);
}
