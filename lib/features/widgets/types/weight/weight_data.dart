import 'package:freezed_annotation/freezed_annotation.dart';

part 'weight_data.freezed.dart';
part 'weight_data.g.dart';

/// Data of the weight tracker, in kg. Without [start] the progress starts at [current].
@freezed
abstract class WeightData with _$WeightData {
  const factory WeightData({
    @Default(0) double current,
    @Default(0) double goal,
    double? start,
    @Default('stable') String trend,
    @Default('') String lastChange,
  }) = _WeightData;

  factory WeightData.fromJson(Map<String, dynamic> json) => _$WeightDataFromJson(json);
}
