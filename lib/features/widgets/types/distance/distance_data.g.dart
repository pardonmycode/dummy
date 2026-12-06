// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'distance_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DistanceData _$DistanceDataFromJson(Map<String, dynamic> json) =>
    _DistanceData(
      goal: (json['goal'] as num?)?.toInt() ?? 10000,
      distance: (json['distance'] as num?)?.toInt() ?? 0,
      activities:
          (json['activities'] as List<dynamic>?)
              ?.map((e) => DistanceActivity.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$DistanceDataToJson(_DistanceData instance) =>
    <String, dynamic>{
      'goal': instance.goal,
      'distance': instance.distance,
      'activities': instance.activities,
    };

_DistanceActivity _$DistanceActivityFromJson(Map<String, dynamic> json) =>
    _DistanceActivity(
      name: json['name'] as String?,
      distance: (json['distance'] as num?)?.toInt() ?? 0,
      time: json['time'] as String? ?? '',
    );

Map<String, dynamic> _$DistanceActivityToJson(_DistanceActivity instance) =>
    <String, dynamic>{
      'name': instance.name,
      'distance': instance.distance,
      'time': instance.time,
    };
