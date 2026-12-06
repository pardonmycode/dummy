// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mood_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MoodData {

 int get mood; String get note; List<int> get week;
/// Create a copy of MoodData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoodDataCopyWith<MoodData> get copyWith => _$MoodDataCopyWithImpl<MoodData>(this as MoodData, _$identity);

  /// Serializes this MoodData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MoodData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoodData&&(identical(other.mood, _this.mood) || other.mood == _this.mood)&&(identical(other.note, _this.note) || other.note == _this.note)&&const DeepCollectionEquality().equals(other.week, _this.week));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MoodData;
  return Object.hash(runtimeType,_this.mood,_this.note,const DeepCollectionEquality().hash(_this.week));
}

@override
String toString() {
  final _this = this as MoodData;
  return 'MoodData(mood: ${_this.mood}, note: ${_this.note}, week: ${_this.week})';
}


}

/// @nodoc
abstract mixin class $MoodDataCopyWith<$Res>  {
  factory $MoodDataCopyWith(MoodData value, $Res Function(MoodData) _then) = _$MoodDataCopyWithImpl;
@useResult
$Res call({
 int mood, String note, List<int> week
});




}
/// @nodoc
class _$MoodDataCopyWithImpl<$Res>
    implements $MoodDataCopyWith<$Res> {
  _$MoodDataCopyWithImpl(this._self, this._then);

  final MoodData _self;
  final $Res Function(MoodData) _then;

/// Create a copy of MoodData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mood = null,Object? note = null,Object? week = null,}) {
  return _then(MoodData(
mood: null == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as int,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [MoodData].
extension MoodDataPatterns on MoodData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoodData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoodData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoodData value)  $default,){
final _that = this;
switch (_that) {
case _MoodData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoodData value)?  $default,){
final _that = this;
switch (_that) {
case _MoodData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int mood,  String note,  List<int> week)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoodData() when $default != null:
return $default(_that.mood,_that.note,_that.week);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int mood,  String note,  List<int> week)  $default,) {final _that = this;
switch (_that) {
case _MoodData():
return $default(_that.mood,_that.note,_that.week);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int mood,  String note,  List<int> week)?  $default,) {final _that = this;
switch (_that) {
case _MoodData() when $default != null:
return $default(_that.mood,_that.note,_that.week);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MoodData implements MoodData {
  const _MoodData({this.mood = 3, this.note = '',  List<int> week = const []}): _week = week;
  factory _MoodData.fromJson(Map<String, dynamic> json) => _$MoodDataFromJson(json);

@override@JsonKey() final  int mood;
@override@JsonKey() final  String note;
 final  List<int> _week;
@override@JsonKey() List<int> get week {
  if (_week is EqualUnmodifiableListView) return _week;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_week);
}


/// Create a copy of MoodData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoodDataCopyWith<_MoodData> get copyWith => __$MoodDataCopyWithImpl<_MoodData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MoodDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoodData&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.week, _week));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mood,note,const DeepCollectionEquality().hash(_week));
}

@override
String toString() {
    return 'MoodData(mood: $mood, note: $note, week: $week)';
}


}

/// @nodoc
abstract mixin class _$MoodDataCopyWith<$Res> implements $MoodDataCopyWith<$Res> {
  factory _$MoodDataCopyWith(_MoodData value, $Res Function(_MoodData) _then) = __$MoodDataCopyWithImpl;
@override @useResult
$Res call({
 int mood, String note, List<int> week
});




}
/// @nodoc
class __$MoodDataCopyWithImpl<$Res>
    implements _$MoodDataCopyWith<$Res> {
  __$MoodDataCopyWithImpl(this._self, this._then);

  final _MoodData _self;
  final $Res Function(_MoodData) _then;

/// Create a copy of MoodData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mood = null,Object? note = null,Object? week = null,}) {
  return _then(_MoodData(
mood: null == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as int,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,week: null == week ? _self._week : week // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}

// dart format on
