import 'package:freezed_annotation/freezed_annotation.dart';

part 'tasks_data.freezed.dart';
part 'tasks_data.g.dart';

/// Data of the tasks widget: today's tasks and how many are done.
@freezed
abstract class TasksData with _$TasksData {
  const factory TasksData({
    @Default([]) List<TaskItem> tasks,
    @Default(0) int completed,
  }) = _TasksData;

  factory TasksData.fromJson(Map<String, dynamic> json) => _$TasksDataFromJson(json);
}

/// One task.
@freezed
abstract class TaskItem with _$TaskItem {
  const factory TaskItem({
    String? title,
    @Default('normal') String priority,
    @Default(false) bool completed,
    @Default('') String time,
  }) = _TaskItem;

  factory TaskItem.fromJson(Map<String, dynamic> json) => _$TaskItemFromJson(json);
}
