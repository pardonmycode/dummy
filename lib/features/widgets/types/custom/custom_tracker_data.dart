import 'package:freezed_annotation/freezed_annotation.dart';

part 'custom_tracker_data.freezed.dart';
part 'custom_tracker_data.g.dart';

/// Data of a tracker the user defines: name, unit, goal and today's entries.
@freezed
abstract class CustomTrackerData with _$CustomTrackerData {
  const factory CustomTrackerData({
    String? name,
    String? unit,
    @Default(100) int goal,
    @Default(0) int current,
    @Default([]) List<CustomEntry> entries,
  }) = _CustomTrackerData;

  factory CustomTrackerData.fromJson(Map<String, dynamic> json) => _$CustomTrackerDataFromJson(json);
}

/// One entry of a custom tracker.
@freezed
abstract class CustomEntry with _$CustomEntry {
  const factory CustomEntry({
    String? name,
    @Default(0) int amount,
    @Default('') String time,
  }) = _CustomEntry;

  factory CustomEntry.fromJson(Map<String, dynamic> json) => _$CustomEntryFromJson(json);
}
