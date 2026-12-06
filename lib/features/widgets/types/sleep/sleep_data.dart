import 'package:freezed_annotation/freezed_annotation.dart';

part 'sleep_data.freezed.dart';
part 'sleep_data.g.dart';

/// Data of the sleep tracker: goal and sleep in hours, quality 0–10.
@freezed
abstract class SleepData with _$SleepData {
  const factory SleepData({
    @Default(8) int goal,
    @Default(0) double slept,
    @Default(0) int quality,
  }) = _SleepData;

  factory SleepData.fromJson(Map<String, dynamic> json) => _$SleepDataFromJson(json);
}
