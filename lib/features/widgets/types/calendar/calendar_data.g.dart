// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CalendarData _$CalendarDataFromJson(Map<String, dynamic> json) =>
    _CalendarData(
      today: json['today'] as String? ?? '',
      events:
          (json['events'] as List<dynamic>?)
              ?.map((e) => CalendarEvent.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      freeSlots:
          (json['freeSlots'] as List<dynamic>?)
              ?.map((e) => TimeSlot.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$CalendarDataToJson(_CalendarData instance) =>
    <String, dynamic>{
      'today': instance.today,
      'events': instance.events,
      'freeSlots': instance.freeSlots,
    };

_CalendarEvent _$CalendarEventFromJson(Map<String, dynamic> json) =>
    _CalendarEvent(
      title: json['title'] as String?,
      start: json['start'] as String? ?? '',
      end: json['end'] as String? ?? '',
      location: json['location'] as String? ?? '',
      allDay: json['allDay'] as bool? ?? false,
    );

Map<String, dynamic> _$CalendarEventToJson(_CalendarEvent instance) =>
    <String, dynamic>{
      'title': instance.title,
      'start': instance.start,
      'end': instance.end,
      'location': instance.location,
      'allDay': instance.allDay,
    };

_TimeSlot _$TimeSlotFromJson(Map<String, dynamic> json) => _TimeSlot(
  start: json['start'] as String? ?? '',
  end: json['end'] as String? ?? '',
);

Map<String, dynamic> _$TimeSlotToJson(_TimeSlot instance) => <String, dynamic>{
  'start': instance.start,
  'end': instance.end,
};
