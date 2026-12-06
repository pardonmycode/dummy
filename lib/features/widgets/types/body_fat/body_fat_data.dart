import 'package:freezed_annotation/freezed_annotation.dart';

part 'body_fat_data.freezed.dart';
part 'body_fat_data.g.dart';

/// Data of the body fat tracker, in percent. Without [start] the progress starts at [current].
@freezed
abstract class BodyFatData with _$BodyFatData {
  const factory BodyFatData({
    @Default(0) double current,
    @Default(0) double goal,
    double? start,
    @Default('stable') String trend,
  }) = _BodyFatData;

  factory BodyFatData.fromJson(Map<String, dynamic> json) => _$BodyFatDataFromJson(json);
}
