// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'body_fat_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BodyFatData {

 double get current; double get goal; double? get start; String get trend;
/// Create a copy of BodyFatData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BodyFatDataCopyWith<BodyFatData> get copyWith => _$BodyFatDataCopyWithImpl<BodyFatData>(this as BodyFatData, _$identity);

  /// Serializes this BodyFatData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BodyFatData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BodyFatData&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.goal, _this.goal) || other.goal == _this.goal)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.trend, _this.trend) || other.trend == _this.trend));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BodyFatData;
  return Object.hash(runtimeType,_this.current,_this.goal,_this.start,_this.trend);
}

@override
String toString() {
  final _this = this as BodyFatData;
  return 'BodyFatData(current: ${_this.current}, goal: ${_this.goal}, start: ${_this.start}, trend: ${_this.trend})';
}


}

/// @nodoc
abstract mixin class $BodyFatDataCopyWith<$Res>  {
  factory $BodyFatDataCopyWith(BodyFatData value, $Res Function(BodyFatData) _then) = _$BodyFatDataCopyWithImpl;
@useResult
$Res call({
 double current, double goal, double? start, String trend
});




}
/// @nodoc
class _$BodyFatDataCopyWithImpl<$Res>
    implements $BodyFatDataCopyWith<$Res> {
  _$BodyFatDataCopyWithImpl(this._self, this._then);

  final BodyFatData _self;
  final $Res Function(BodyFatData) _then;

/// Create a copy of BodyFatData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? current = null,Object? goal = null,Object? start = freezed,Object? trend = null,}) {
  return _then(BodyFatData(
current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as double,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as double,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as double?,trend: null == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BodyFatData].
extension BodyFatDataPatterns on BodyFatData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BodyFatData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BodyFatData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BodyFatData value)  $default,){
final _that = this;
switch (_that) {
case _BodyFatData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BodyFatData value)?  $default,){
final _that = this;
switch (_that) {
case _BodyFatData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double current,  double goal,  double? start,  String trend)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BodyFatData() when $default != null:
return $default(_that.current,_that.goal,_that.start,_that.trend);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double current,  double goal,  double? start,  String trend)  $default,) {final _that = this;
switch (_that) {
case _BodyFatData():
return $default(_that.current,_that.goal,_that.start,_that.trend);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double current,  double goal,  double? start,  String trend)?  $default,) {final _that = this;
switch (_that) {
case _BodyFatData() when $default != null:
return $default(_that.current,_that.goal,_that.start,_that.trend);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BodyFatData implements BodyFatData {
  const _BodyFatData({this.current = 0, this.goal = 0, this.start, this.trend = 'stable'});
  factory _BodyFatData.fromJson(Map<String, dynamic> json) => _$BodyFatDataFromJson(json);

@override@JsonKey() final  double current;
@override@JsonKey() final  double goal;
@override final  double? start;
@override@JsonKey() final  String trend;

/// Create a copy of BodyFatData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BodyFatDataCopyWith<_BodyFatData> get copyWith => __$BodyFatDataCopyWithImpl<_BodyFatData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BodyFatDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BodyFatData&&(identical(other.current, current) || other.current == current)&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.start, start) || other.start == start)&&(identical(other.trend, trend) || other.trend == trend));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,current,goal,start,trend);
}

@override
String toString() {
    return 'BodyFatData(current: $current, goal: $goal, start: $start, trend: $trend)';
}


}

/// @nodoc
abstract mixin class _$BodyFatDataCopyWith<$Res> implements $BodyFatDataCopyWith<$Res> {
  factory _$BodyFatDataCopyWith(_BodyFatData value, $Res Function(_BodyFatData) _then) = __$BodyFatDataCopyWithImpl;
@override @useResult
$Res call({
 double current, double goal, double? start, String trend
});




}
/// @nodoc
class __$BodyFatDataCopyWithImpl<$Res>
    implements _$BodyFatDataCopyWith<$Res> {
  __$BodyFatDataCopyWithImpl(this._self, this._then);

  final _BodyFatData _self;
  final $Res Function(_BodyFatData) _then;

/// Create a copy of BodyFatData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? current = null,Object? goal = null,Object? start = freezed,Object? trend = null,}) {
  return _then(_BodyFatData(
current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as double,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as double,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as double?,trend: null == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
