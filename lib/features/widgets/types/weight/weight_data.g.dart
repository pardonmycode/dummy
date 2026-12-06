// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weight_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WeightData _$WeightDataFromJson(Map<String, dynamic> json) => _WeightData(
  current: (json['current'] as num?)?.toDouble() ?? 0,
  goal: (json['goal'] as num?)?.toDouble() ?? 0,
  start: (json['start'] as num?)?.toDouble(),
  trend: json['trend'] as String? ?? 'stable',
  lastChange: json['lastChange'] as String? ?? '',
);

Map<String, dynamic> _$WeightDataToJson(_WeightData instance) =>
    <String, dynamic>{
      'current': instance.current,
      'goal': instance.goal,
      'start': instance.start,
      'trend': instance.trend,
      'lastChange': instance.lastChange,
    };
