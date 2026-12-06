// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sleep_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SleepData _$SleepDataFromJson(Map<String, dynamic> json) => _SleepData(
  goal: (json['goal'] as num?)?.toInt() ?? 8,
  slept: (json['slept'] as num?)?.toDouble() ?? 0,
  quality: (json['quality'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$SleepDataToJson(_SleepData instance) =>
    <String, dynamic>{
      'goal': instance.goal,
      'slept': instance.slept,
      'quality': instance.quality,
    };
