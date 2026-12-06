// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'body_fat_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BodyFatData _$BodyFatDataFromJson(Map<String, dynamic> json) => _BodyFatData(
  current: (json['current'] as num?)?.toDouble() ?? 0,
  goal: (json['goal'] as num?)?.toDouble() ?? 0,
  start: (json['start'] as num?)?.toDouble(),
  trend: json['trend'] as String? ?? 'stable',
);

Map<String, dynamic> _$BodyFatDataToJson(_BodyFatData instance) =>
    <String, dynamic>{
      'current': instance.current,
      'goal': instance.goal,
      'start': instance.start,
      'trend': instance.trend,
    };
