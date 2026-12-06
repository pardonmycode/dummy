import 'package:freezed_annotation/freezed_annotation.dart';

part 'mood_data.freezed.dart';
part 'mood_data.g.dart';

/// Data of the mood tracker: today's mood (1–5), a note and the last days.
@freezed
abstract class MoodData with _$MoodData {
  const factory MoodData({
    @Default(3) int mood,
    @Default('') String note,
    @Default([]) List<int> week,
  }) = _MoodData;

  factory MoodData.fromJson(Map<String, dynamic> json) => _$MoodDataFromJson(json);
}
