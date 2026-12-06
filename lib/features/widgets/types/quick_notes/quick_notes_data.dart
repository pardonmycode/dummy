import 'package:freezed_annotation/freezed_annotation.dart';

part 'quick_notes_data.freezed.dart';
part 'quick_notes_data.g.dart';

/// Data of the notes widget.
@freezed
abstract class QuickNotesData with _$QuickNotesData {
  const factory QuickNotesData({
    @Default([]) List<QuickNote> notes,
  }) = _QuickNotesData;

  factory QuickNotesData.fromJson(Map<String, dynamic> json) => _$QuickNotesDataFromJson(json);
}

/// One note; [type] is text or voice.
@freezed
abstract class QuickNote with _$QuickNote {
  const factory QuickNote({
    @Default('') String content,
    @Default('text') String type,
    @Default('') String timestamp,
    @Default([]) List<String> tags,
  }) = _QuickNote;

  factory QuickNote.fromJson(Map<String, dynamic> json) => _$QuickNoteFromJson(json);
}
