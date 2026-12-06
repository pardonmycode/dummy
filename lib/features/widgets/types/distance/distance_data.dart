import 'package:freezed_annotation/freezed_annotation.dart';

part 'distance_data.freezed.dart';
part 'distance_data.g.dart';

/// Data of the distance tracker, in metres.
@freezed
abstract class DistanceData with _$DistanceData {
  const factory DistanceData({
    @Default(10000) int goal,
    @Default(0) int distance,
    @Default([]) List<DistanceActivity> activities,
  }) = _DistanceData;

  factory DistanceData.fromJson(Map<String, dynamic> json) => _$DistanceDataFromJson(json);
}

/// One activity with its distance in metres.
@freezed
abstract class DistanceActivity with _$DistanceActivity {
  const factory DistanceActivity({
    String? name,
    @Default(0) int distance,
    @Default('') String time,
  }) = _DistanceActivity;

  factory DistanceActivity.fromJson(Map<String, dynamic> json) => _$DistanceActivityFromJson(json);
}
