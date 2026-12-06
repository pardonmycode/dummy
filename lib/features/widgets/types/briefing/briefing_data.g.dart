// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'briefing_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BriefingData _$BriefingDataFromJson(Map<String, dynamic> json) =>
    _BriefingData(
      summary: json['summary'] as String? ?? '',
      weather: json['weather'] as String? ?? '',
      appointments:
          (json['appointments'] as List<dynamic>?)
              ?.map((e) => BriefingItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      tasks:
          (json['tasks'] as List<dynamic>?)
              ?.map((e) => BriefingItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      news:
          (json['news'] as List<dynamic>?)
              ?.map((e) => BriefingItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$BriefingDataToJson(_BriefingData instance) =>
    <String, dynamic>{
      'summary': instance.summary,
      'weather': instance.weather,
      'appointments': instance.appointments,
      'tasks': instance.tasks,
      'news': instance.news,
    };

_BriefingItem _$BriefingItemFromJson(Map<String, dynamic> json) =>
    _BriefingItem(
      title: json['title'] as String?,
      headline: json['headline'] as String?,
    );

Map<String, dynamic> _$BriefingItemToJson(_BriefingItem instance) =>
    <String, dynamic>{'title': instance.title, 'headline': instance.headline};
