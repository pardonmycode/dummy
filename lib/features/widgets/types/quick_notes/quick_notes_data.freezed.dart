// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quick_notes_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QuickNotesData {

 List<QuickNote> get notes;
/// Create a copy of QuickNotesData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuickNotesDataCopyWith<QuickNotesData> get copyWith => _$QuickNotesDataCopyWithImpl<QuickNotesData>(this as QuickNotesData, _$identity);

  /// Serializes this QuickNotesData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QuickNotesData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuickNotesData&&const DeepCollectionEquality().equals(other.notes, _this.notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QuickNotesData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.notes));
}

@override
String toString() {
  final _this = this as QuickNotesData;
  return 'QuickNotesData(notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $QuickNotesDataCopyWith<$Res>  {
  factory $QuickNotesDataCopyWith(QuickNotesData value, $Res Function(QuickNotesData) _then) = _$QuickNotesDataCopyWithImpl;
@useResult
$Res call({
 List<QuickNote> notes
});




}
/// @nodoc
class _$QuickNotesDataCopyWithImpl<$Res>
    implements $QuickNotesDataCopyWith<$Res> {
  _$QuickNotesDataCopyWithImpl(this._self, this._then);

  final QuickNotesData _self;
  final $Res Function(QuickNotesData) _then;

/// Create a copy of QuickNotesData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notes = null,}) {
  return _then(QuickNotesData(
notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as List<QuickNote>,
  ));
}

}


/// Adds pattern-matching-related methods to [QuickNotesData].
extension QuickNotesDataPatterns on QuickNotesData {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuickNotesData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuickNotesData() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuickNotesData value)  $default,){
final _that = this;
switch (_that) {
case _QuickNotesData():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuickNotesData value)?  $default,){
final _that = this;
switch (_that) {
case _QuickNotesData() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<QuickNote> notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuickNotesData() when $default != null:
return $default(_that.notes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<QuickNote> notes)  $default,) {final _that = this;
switch (_that) {
case _QuickNotesData():
return $default(_that.notes);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<QuickNote> notes)?  $default,) {final _that = this;
switch (_that) {
case _QuickNotesData() when $default != null:
return $default(_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuickNotesData implements QuickNotesData {
  const _QuickNotesData({ List<QuickNote> notes = const []}): _notes = notes;
  factory _QuickNotesData.fromJson(Map<String, dynamic> json) => _$QuickNotesDataFromJson(json);

 final  List<QuickNote> _notes;
@override@JsonKey() List<QuickNote> get notes {
  if (_notes is EqualUnmodifiableListView) return _notes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notes);
}


/// Create a copy of QuickNotesData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuickNotesDataCopyWith<_QuickNotesData> get copyWith => __$QuickNotesDataCopyWithImpl<_QuickNotesData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuickNotesDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuickNotesData&&const DeepCollectionEquality().equals(other.notes, _notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_notes));
}

@override
String toString() {
    return 'QuickNotesData(notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$QuickNotesDataCopyWith<$Res> implements $QuickNotesDataCopyWith<$Res> {
  factory _$QuickNotesDataCopyWith(_QuickNotesData value, $Res Function(_QuickNotesData) _then) = __$QuickNotesDataCopyWithImpl;
@override @useResult
$Res call({
 List<QuickNote> notes
});




}
/// @nodoc
class __$QuickNotesDataCopyWithImpl<$Res>
    implements _$QuickNotesDataCopyWith<$Res> {
  __$QuickNotesDataCopyWithImpl(this._self, this._then);

  final _QuickNotesData _self;
  final $Res Function(_QuickNotesData) _then;

/// Create a copy of QuickNotesData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notes = null,}) {
  return _then(_QuickNotesData(
notes: null == notes ? _self._notes : notes // ignore: cast_nullable_to_non_nullable
as List<QuickNote>,
  ));
}


}


/// @nodoc
mixin _$QuickNote {

 String get content; String get type; String get timestamp; List<String> get tags;
/// Create a copy of QuickNote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuickNoteCopyWith<QuickNote> get copyWith => _$QuickNoteCopyWithImpl<QuickNote>(this as QuickNote, _$identity);

  /// Serializes this QuickNote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QuickNote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuickNote&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.timestamp, _this.timestamp) || other.timestamp == _this.timestamp)&&const DeepCollectionEquality().equals(other.tags, _this.tags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QuickNote;
  return Object.hash(runtimeType,_this.content,_this.type,_this.timestamp,const DeepCollectionEquality().hash(_this.tags));
}

@override
String toString() {
  final _this = this as QuickNote;
  return 'QuickNote(content: ${_this.content}, type: ${_this.type}, timestamp: ${_this.timestamp}, tags: ${_this.tags})';
}


}

/// @nodoc
abstract mixin class $QuickNoteCopyWith<$Res>  {
  factory $QuickNoteCopyWith(QuickNote value, $Res Function(QuickNote) _then) = _$QuickNoteCopyWithImpl;
@useResult
$Res call({
 String content, String type, String timestamp, List<String> tags
});




}
/// @nodoc
class _$QuickNoteCopyWithImpl<$Res>
    implements $QuickNoteCopyWith<$Res> {
  _$QuickNoteCopyWithImpl(this._self, this._then);

  final QuickNote _self;
  final $Res Function(QuickNote) _then;

/// Create a copy of QuickNote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? content = null,Object? type = null,Object? timestamp = null,Object? tags = null,}) {
  return _then(QuickNote(
content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [QuickNote].
extension QuickNotePatterns on QuickNote {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuickNote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuickNote() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuickNote value)  $default,){
final _that = this;
switch (_that) {
case _QuickNote():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuickNote value)?  $default,){
final _that = this;
switch (_that) {
case _QuickNote() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String content,  String type,  String timestamp,  List<String> tags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuickNote() when $default != null:
return $default(_that.content,_that.type,_that.timestamp,_that.tags);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String content,  String type,  String timestamp,  List<String> tags)  $default,) {final _that = this;
switch (_that) {
case _QuickNote():
return $default(_that.content,_that.type,_that.timestamp,_that.tags);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String content,  String type,  String timestamp,  List<String> tags)?  $default,) {final _that = this;
switch (_that) {
case _QuickNote() when $default != null:
return $default(_that.content,_that.type,_that.timestamp,_that.tags);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuickNote implements QuickNote {
  const _QuickNote({this.content = '', this.type = 'text', this.timestamp = '',  List<String> tags = const []}): _tags = tags;
  factory _QuickNote.fromJson(Map<String, dynamic> json) => _$QuickNoteFromJson(json);

@override@JsonKey() final  String content;
@override@JsonKey() final  String type;
@override@JsonKey() final  String timestamp;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}


/// Create a copy of QuickNote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuickNoteCopyWith<_QuickNote> get copyWith => __$QuickNoteCopyWithImpl<_QuickNote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuickNoteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuickNote&&(identical(other.content, content) || other.content == content)&&(identical(other.type, type) || other.type == type)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&const DeepCollectionEquality().equals(other.tags, _tags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,content,type,timestamp,const DeepCollectionEquality().hash(_tags));
}

@override
String toString() {
    return 'QuickNote(content: $content, type: $type, timestamp: $timestamp, tags: $tags)';
}


}

/// @nodoc
abstract mixin class _$QuickNoteCopyWith<$Res> implements $QuickNoteCopyWith<$Res> {
  factory _$QuickNoteCopyWith(_QuickNote value, $Res Function(_QuickNote) _then) = __$QuickNoteCopyWithImpl;
@override @useResult
$Res call({
 String content, String type, String timestamp, List<String> tags
});




}
/// @nodoc
class __$QuickNoteCopyWithImpl<$Res>
    implements _$QuickNoteCopyWith<$Res> {
  __$QuickNoteCopyWithImpl(this._self, this._then);

  final _QuickNote _self;
  final $Res Function(_QuickNote) _then;

/// Create a copy of QuickNote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? content = null,Object? type = null,Object? timestamp = null,Object? tags = null,}) {
  return _then(_QuickNote(
content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
