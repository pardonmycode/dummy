// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stress_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StressData _$StressDataFromJson(Map<String, dynamic> json) => _StressData(
  level: (json['level'] as num?)?.toInt() ?? 50,
  advice: json['advice'] as String? ?? '',
);

Map<String, dynamic> _$StressDataToJson(_StressData instance) =>
    <String, dynamic>{'level': instance.level, 'advice': instance.advice};
