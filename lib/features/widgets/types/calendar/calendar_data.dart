import 'package:freezed_annotation/freezed_annotation.dart';

part 'calendar_data.freezed.dart';
part 'calendar_data.g.dart';

/// Data of the calendar widget: today's date as text, events and free slots.
@freezed
abstract class CalendarData with _$CalendarData {
  const factory CalendarData({
    @Default('') String today,
    @Default([]) List<CalendarEvent> events,
    @Default([]) List<TimeSlot> freeSlots,
  }) = _CalendarData;

  factory CalendarData.fromJson(Map<String, dynamic> json) => _$CalendarDataFromJson(json);
}

/// One event; times as HH:MM.
@freezed
abstract class CalendarEvent with _$CalendarEvent {
  const factory CalendarEvent({
    String? title,
    @Default('') String start,
    @Default('') String end,
    @Default('') String location,
    @Default(false) bool allDay,
  }) = _CalendarEvent;

  factory CalendarEvent.fromJson(Map<String, dynamic> json) => _$CalendarEventFromJson(json);
}

/// A free time slot; times as HH:MM.
@freezed
abstract class TimeSlot with _$TimeSlot {
  const factory TimeSlot({
    @Default('') String start,
    @Default('') String end,
  }) = _TimeSlot;

  factory TimeSlot.fromJson(Map<String, dynamic> json) => _$TimeSlotFromJson(json);
}
