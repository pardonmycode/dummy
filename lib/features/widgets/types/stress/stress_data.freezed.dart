// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stress_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StressData {

 int get level; String get advice;
/// Create a copy of StressData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StressDataCopyWith<StressData> get copyWith => _$StressDataCopyWithImpl<StressData>(this as StressData, _$identity);

  /// Serializes this StressData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StressData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StressData&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.advice, _this.advice) || other.advice == _this.advice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StressData;
  return Object.hash(runtimeType,_this.level,_this.advice);
}

@override
String toString() {
  final _this = this as StressData;
  return 'StressData(level: ${_this.level}, advice: ${_this.advice})';
}


}

/// @nodoc
abstract mixin class $StressDataCopyWith<$Res>  {
  factory $StressDataCopyWith(StressData value, $Res Function(StressData) _then) = _$StressDataCopyWithImpl;
@useResult
$Res call({
 int level, String advice
});




}
/// @nodoc
class _$StressDataCopyWithImpl<$Res>
    implements $StressDataCopyWith<$Res> {
  _$StressDataCopyWithImpl(this._self, this._then);

  final StressData _self;
  final $Res Function(StressData) _then;

/// Create a copy of StressData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? level = null,Object? advice = null,}) {
  return _then(StressData(
level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,advice: null == advice ? _self.advice : advice // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [StressData].
extension StressDataPatterns on StressData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StressData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StressData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StressData value)  $default,){
final _that = this;
switch (_that) {
case _StressData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StressData value)?  $default,){
final _that = this;
switch (_that) {
case _StressData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int level,  String advice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StressData() when $default != null:
return $default(_that.level,_that.advice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int level,  String advice)  $default,) {final _that = this;
switch (_that) {
case _StressData():
return $default(_that.level,_that.advice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int level,  String advice)?  $default,) {final _that = this;
switch (_that) {
case _StressData() when $default != null:
return $default(_that.level,_that.advice);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StressData implements StressData {
  const _StressData({this.level = 50, this.advice = ''});
  factory _StressData.fromJson(Map<String, dynamic> json) => _$StressDataFromJson(json);

@override@JsonKey() final  int level;
@override@JsonKey() final  String advice;

/// Create a copy of StressData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StressDataCopyWith<_StressData> get copyWith => __$StressDataCopyWithImpl<_StressData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StressDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StressData&&(identical(other.level, level) || other.level == level)&&(identical(other.advice, advice) || other.advice == advice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,level,advice);
}

@override
String toString() {
    return 'StressData(level: $level, advice: $advice)';
}


}

/// @nodoc
abstract mixin class _$StressDataCopyWith<$Res> implements $StressDataCopyWith<$Res> {
  factory _$StressDataCopyWith(_StressData value, $Res Function(_StressData) _then) = __$StressDataCopyWithImpl;
@override @useResult
$Res call({
 int level, String advice
});




}
/// @nodoc
class __$StressDataCopyWithImpl<$Res>
    implements _$StressDataCopyWith<$Res> {
  __$StressDataCopyWithImpl(this._self, this._then);

  final _StressData _self;
  final $Res Function(_StressData) _then;

/// Create a copy of StressData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? level = null,Object? advice = null,}) {
  return _then(_StressData(
level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,advice: null == advice ? _self.advice : advice // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
