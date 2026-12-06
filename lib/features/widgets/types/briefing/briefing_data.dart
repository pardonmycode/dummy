import 'package:freezed_annotation/freezed_annotation.dart';

part 'briefing_data.freezed.dart';
part 'briefing_data.g.dart';

/// Data of the daily briefing: AI summary, weather text and short lists.
@freezed
abstract class BriefingData with _$BriefingData {
  const factory BriefingData({
    @Default('') String summary,
    @Default('') String weather,
    @Default([]) List<BriefingItem> appointments,
    @Default([]) List<BriefingItem> tasks,
    @Default([]) List<BriefingItem> news,
  }) = _BriefingData;

  factory BriefingData.fromJson(Map<String, dynamic> json) => _$BriefingDataFromJson(json);
}

/// One line of the briefing: appointments and tasks have a title, news a headline.
@freezed
abstract class BriefingItem with _$BriefingItem {
  const factory BriefingItem({
    String? title,
    String? headline,
  }) = _BriefingItem;

  factory BriefingItem.fromJson(Map<String, dynamic> json) => _$BriefingItemFromJson(json);
}
