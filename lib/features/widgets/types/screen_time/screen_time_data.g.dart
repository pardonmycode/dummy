// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'screen_time_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScreenTimeData _$ScreenTimeDataFromJson(Map<String, dynamic> json) =>
    _ScreenTimeData(
      total: (json['total'] as num?)?.toInt() ?? 0,
      goal: (json['goal'] as num?)?.toInt() ?? 480,
      apps:
          (json['apps'] as List<dynamic>?)
              ?.map((e) => AppUsage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$ScreenTimeDataToJson(_ScreenTimeData instance) =>
    <String, dynamic>{
      'total': instance.total,
      'goal': instance.goal,
      'apps': instance.apps,
    };

_AppUsage _$AppUsageFromJson(Map<String, dynamic> json) => _AppUsage(
  name: json['name'] as String?,
  minutes: (json['minutes'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$AppUsageToJson(_AppUsage instance) => <String, dynamic>{
  'name': instance.name,
  'minutes': instance.minutes,
};
