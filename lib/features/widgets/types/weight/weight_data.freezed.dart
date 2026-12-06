// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weight_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WeightData {

 double get current; double get goal; double? get start; String get trend; String get lastChange;
/// Create a copy of WeightData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeightDataCopyWith<WeightData> get copyWith => _$WeightDataCopyWithImpl<WeightData>(this as WeightData, _$identity);

  /// Serializes this WeightData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WeightData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeightData&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.goal, _this.goal) || other.goal == _this.goal)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.trend, _this.trend) || other.trend == _this.trend)&&(identical(other.lastChange, _this.lastChange) || other.lastChange == _this.lastChange));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WeightData;
  return Object.hash(runtimeType,_this.current,_this.goal,_this.start,_this.trend,_this.lastChange);
}

@override
String toString() {
  final _this = this as WeightData;
  return 'WeightData(current: ${_this.current}, goal: ${_this.goal}, start: ${_this.start}, trend: ${_this.trend}, lastChange: ${_this.lastChange})';
}


}

/// @nodoc
abstract mixin class $WeightDataCopyWith<$Res>  {
  factory $WeightDataCopyWith(WeightData value, $Res Function(WeightData) _then) = _$WeightDataCopyWithImpl;
@useResult
$Res call({
 double current, double goal, double? start, String trend, String lastChange
});




}
/// @nodoc
class _$WeightDataCopyWithImpl<$Res>
    implements $WeightDataCopyWith<$Res> {
  _$WeightDataCopyWithImpl(this._self, this._then);

  final WeightData _self;
  final $Res Function(WeightData) _then;

/// Create a copy of WeightData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? current = null,Object? goal = null,Object? start = freezed,Object? trend = null,Object? lastChange = null,}) {
  return _then(WeightData(
current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as double,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as double,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as double?,trend: null == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as String,lastChange: null == lastChange ? _self.lastChange : lastChange // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WeightData].
extension WeightDataPatterns on WeightData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeightData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeightData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeightData value)  $default,){
final _that = this;
switch (_that) {
case _WeightData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeightData value)?  $default,){
final _that = this;
switch (_that) {
case _WeightData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double current,  double goal,  double? start,  String trend,  String lastChange)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeightData() when $default != null:
return $default(_that.current,_that.goal,_that.start,_that.trend,_that.lastChange);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double current,  double goal,  double? start,  String trend,  String lastChange)  $default,) {final _that = this;
switch (_that) {
case _WeightData():
return $default(_that.current,_that.goal,_that.start,_that.trend,_that.lastChange);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double current,  double goal,  double? start,  String trend,  String lastChange)?  $default,) {final _that = this;
switch (_that) {
case _WeightData() when $default != null:
return $default(_that.current,_that.goal,_that.start,_that.trend,_that.lastChange);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WeightData implements WeightData {
  const _WeightData({this.current = 0, this.goal = 0, this.start, this.trend = 'stable', this.lastChange = ''});
  factory _WeightData.fromJson(Map<String, dynamic> json) => _$WeightDataFromJson(json);

@override@JsonKey() final  double current;
@override@JsonKey() final  double goal;
@override final  double? start;
@override@JsonKey() final  String trend;
@override@JsonKey() final  String lastChange;

/// Create a copy of WeightData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeightDataCopyWith<_WeightData> get copyWith => __$WeightDataCopyWithImpl<_WeightData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WeightDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeightData&&(identical(other.current, current) || other.current == current)&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.start, start) || other.start == start)&&(identical(other.trend, trend) || other.trend == trend)&&(identical(other.lastChange, lastChange) || other.lastChange == lastChange));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,current,goal,start,trend,lastChange);
}

@override
String toString() {
    return 'WeightData(current: $current, goal: $goal, start: $start, trend: $trend, lastChange: $lastChange)';
}


}

/// @nodoc
abstract mixin class _$WeightDataCopyWith<$Res> implements $WeightDataCopyWith<$Res> {
  factory _$WeightDataCopyWith(_WeightData value, $Res Function(_WeightData) _then) = __$WeightDataCopyWithImpl;
@override @useResult
$Res call({
 double current, double goal, double? start, String trend, String lastChange
});




}
/// @nodoc
class __$WeightDataCopyWithImpl<$Res>
    implements _$WeightDataCopyWith<$Res> {
  __$WeightDataCopyWithImpl(this._self, this._then);

  final _WeightData _self;
  final $Res Function(_WeightData) _then;

/// Create a copy of WeightData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? current = null,Object? goal = null,Object? start = freezed,Object? trend = null,Object? lastChange = null,}) {
  return _then(_WeightData(
current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as double,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as double,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as double?,trend: null == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as String,lastChange: null == lastChange ? _self.lastChange : lastChange // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
