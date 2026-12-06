// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mood_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MoodData _$MoodDataFromJson(Map<String, dynamic> json) => _MoodData(
  mood: (json['mood'] as num?)?.toInt() ?? 3,
  note: json['note'] as String? ?? '',
  week:
      (json['week'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const [],
);

Map<String, dynamic> _$MoodDataToJson(_MoodData instance) => <String, dynamic>{
  'mood': instance.mood,
  'note': instance.note,
  'week': instance.week,
};
