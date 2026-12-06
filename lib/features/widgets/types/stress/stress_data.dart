import 'package:freezed_annotation/freezed_annotation.dart';

part 'stress_data.freezed.dart';
part 'stress_data.g.dart';

/// Data of the stress tracker: level 0–100 and a tip.
@freezed
abstract class StressData with _$StressData {
  const factory StressData({
    @Default(50) int level,
    @Default('') String advice,
  }) = _StressData;

  factory StressData.fromJson(Map<String, dynamic> json) => _$StressDataFromJson(json);
}
