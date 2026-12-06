// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'heart_rate_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HeartRateData {

 int get current; int get resting; int get max; String get trend;
/// Create a copy of HeartRateData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HeartRateDataCopyWith<HeartRateData> get copyWith => _$HeartRateDataCopyWithImpl<HeartRateData>(this as HeartRateData, _$identity);

  /// Serializes this HeartRateData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HeartRateData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HeartRateData&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.resting, _this.resting) || other.resting == _this.resting)&&(identical(other.max, _this.max) || other.max == _this.max)&&(identical(other.trend, _this.trend) || other.trend == _this.trend));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HeartRateData;
  return Object.hash(runtimeType,_this.current,_this.resting,_this.max,_this.trend);
}

@override
String toString() {
  final _this = this as HeartRateData;
  return 'HeartRateData(current: ${_this.current}, resting: ${_this.resting}, max: ${_this.max}, trend: ${_this.trend})';
}


}

/// @nodoc
abstract mixin class $HeartRateDataCopyWith<$Res>  {
  factory $HeartRateDataCopyWith(HeartRateData value, $Res Function(HeartRateData) _then) = _$HeartRateDataCopyWithImpl;
@useResult
$Res call({
 int current, int resting, int max, String trend
});




}
/// @nodoc
class _$HeartRateDataCopyWithImpl<$Res>
    implements $HeartRateDataCopyWith<$Res> {
  _$HeartRateDataCopyWithImpl(this._self, this._then);

  final HeartRateData _self;
  final $Res Function(HeartRateData) _then;

/// Create a copy of HeartRateData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? current = null,Object? resting = null,Object? max = null,Object? trend = null,}) {
  return _then(HeartRateData(
current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as int,resting: null == resting ? _self.resting : resting // ignore: cast_nullable_to_non_nullable
as int,max: null == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as int,trend: null == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HeartRateData].
extension HeartRateDataPatterns on HeartRateData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HeartRateData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HeartRateData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HeartRateData value)  $default,){
final _that = this;
switch (_that) {
case _HeartRateData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HeartRateData value)?  $default,){
final _that = this;
switch (_that) {
case _HeartRateData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int current,  int resting,  int max,  String trend)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HeartRateData() when $default != null:
return $default(_that.current,_that.resting,_that.max,_that.trend);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int current,  int resting,  int max,  String trend)  $default,) {final _that = this;
switch (_that) {
case _HeartRateData():
return $default(_that.current,_that.resting,_that.max,_that.trend);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int current,  int resting,  int max,  String trend)?  $default,) {final _that = this;
switch (_that) {
case _HeartRateData() when $default != null:
return $default(_that.current,_that.resting,_that.max,_that.trend);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HeartRateData implements HeartRateData {
  const _HeartRateData({this.current = 0, this.resting = 0, this.max = 0, this.trend = 'stable'});
  factory _HeartRateData.fromJson(Map<String, dynamic> json) => _$HeartRateDataFromJson(json);

@override@JsonKey() final  int current;
@override@JsonKey() final  int resting;
@override@JsonKey() final  int max;
@override@JsonKey() final  String trend;

/// Create a copy of HeartRateData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HeartRateDataCopyWith<_HeartRateData> get copyWith => __$HeartRateDataCopyWithImpl<_HeartRateData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HeartRateDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HeartRateData&&(identical(other.current, current) || other.current == current)&&(identical(other.resting, resting) || other.resting == resting)&&(identical(other.max, max) || other.max == max)&&(identical(other.trend, trend) || other.trend == trend));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,current,resting,max,trend);
}

@override
String toString() {
    return 'HeartRateData(current: $current, resting: $resting, max: $max, trend: $trend)';
}


}

/// @nodoc
abstract mixin class _$HeartRateDataCopyWith<$Res> implements $HeartRateDataCopyWith<$Res> {
  factory _$HeartRateDataCopyWith(_HeartRateData value, $Res Function(_HeartRateData) _then) = __$HeartRateDataCopyWithImpl;
@override @useResult
$Res call({
 int current, int resting, int max, String trend
});




}
/// @nodoc
class __$HeartRateDataCopyWithImpl<$Res>
    implements _$HeartRateDataCopyWith<$Res> {
  __$HeartRateDataCopyWithImpl(this._self, this._then);

  final _HeartRateData _self;
  final $Res Function(_HeartRateData) _then;

/// Create a copy of HeartRateData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? current = null,Object? resting = null,Object? max = null,Object? trend = null,}) {
  return _then(_HeartRateData(
current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as int,resting: null == resting ? _self.resting : resting // ignore: cast_nullable_to_non_nullable
as int,max: null == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as int,trend: null == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
