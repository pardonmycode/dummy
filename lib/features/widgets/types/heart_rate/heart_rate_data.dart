import 'package:freezed_annotation/freezed_annotation.dart';

part 'heart_rate_data.freezed.dart';
part 'heart_rate_data.g.dart';

/// Data of the heart rate tracker, in beats per minute.
@freezed
abstract class HeartRateData with _$HeartRateData {
  const factory HeartRateData({
    @Default(0) int current,
    @Default(0) int resting,
    @Default(0) int max,
    @Default('stable') String trend,
  }) = _HeartRateData;

  factory HeartRateData.fromJson(Map<String, dynamic> json) => _$HeartRateDataFromJson(json);
}
