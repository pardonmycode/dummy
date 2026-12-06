// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tasks_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TasksData _$TasksDataFromJson(Map<String, dynamic> json) => _TasksData(
  tasks:
      (json['tasks'] as List<dynamic>?)
          ?.map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  completed: (json['completed'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$TasksDataToJson(_TasksData instance) =>
    <String, dynamic>{'tasks': instance.tasks, 'completed': instance.completed};

_TaskItem _$TaskItemFromJson(Map<String, dynamic> json) => _TaskItem(
  title: json['title'] as String?,
  priority: json['priority'] as String? ?? 'normal',
  completed: json['completed'] as bool? ?? false,
  time: json['time'] as String? ?? '',
);

Map<String, dynamic> _$TaskItemToJson(_TaskItem instance) => <String, dynamic>{
  'title': instance.title,
  'priority': instance.priority,
  'completed': instance.completed,
  'time': instance.time,
};
