// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quick_notes_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_QuickNotesData _$QuickNotesDataFromJson(Map<String, dynamic> json) =>
    _QuickNotesData(
      notes:
          (json['notes'] as List<dynamic>?)
              ?.map((e) => QuickNote.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$QuickNotesDataToJson(_QuickNotesData instance) =>
    <String, dynamic>{'notes': instance.notes};

_QuickNote _$QuickNoteFromJson(Map<String, dynamic> json) => _QuickNote(
  content: json['content'] as String? ?? '',
  type: json['type'] as String? ?? 'text',
  timestamp: json['timestamp'] as String? ?? '',
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
);

Map<String, dynamic> _$QuickNoteToJson(_QuickNote instance) =>
    <String, dynamic>{
      'content': instance.content,
      'type': instance.type,
      'timestamp': instance.timestamp,
      'tags': instance.tags,
    };
