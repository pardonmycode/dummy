// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_tracker_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CustomTrackerData _$CustomTrackerDataFromJson(Map<String, dynamic> json) =>
    _CustomTrackerData(
      name: json['name'] as String?,
      unit: json['unit'] as String?,
      goal: (json['goal'] as num?)?.toInt() ?? 100,
      current: (json['current'] as num?)?.toInt() ?? 0,
      entries:
          (json['entries'] as List<dynamic>?)
              ?.map((e) => CustomEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$CustomTrackerDataToJson(_CustomTrackerData instance) =>
    <String, dynamic>{
      'name': instance.name,
      'unit': instance.unit,
      'goal': instance.goal,
      'current': instance.current,
      'entries': instance.entries,
    };

_CustomEntry _$CustomEntryFromJson(Map<String, dynamic> json) => _CustomEntry(
  name: json['name'] as String?,
  amount: (json['amount'] as num?)?.toInt() ?? 0,
  time: json['time'] as String? ?? '',
);

Map<String, dynamic> _$CustomEntryToJson(_CustomEntry instance) =>
    <String, dynamic>{
      'name': instance.name,
      'amount': instance.amount,
      'time': instance.time,
    };
