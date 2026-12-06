// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'heart_rate_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HeartRateData _$HeartRateDataFromJson(Map<String, dynamic> json) =>
    _HeartRateData(
      current: (json['current'] as num?)?.toInt() ?? 0,
      resting: (json['resting'] as num?)?.toInt() ?? 0,
      max: (json['max'] as num?)?.toInt() ?? 0,
      trend: json['trend'] as String? ?? 'stable',
    );

Map<String, dynamic> _$HeartRateDataToJson(_HeartRateData instance) =>
    <String, dynamic>{
      'current': instance.current,
      'resting': instance.resting,
      'max': instance.max,
      'trend': instance.trend,
    };
