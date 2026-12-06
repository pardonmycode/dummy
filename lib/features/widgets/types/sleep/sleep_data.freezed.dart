// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sleep_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SleepData {

 int get goal; double get slept; int get quality;
/// Create a copy of SleepData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SleepDataCopyWith<SleepData> get copyWith => _$SleepDataCopyWithImpl<SleepData>(this as SleepData, _$identity);

  /// Serializes this SleepData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SleepData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SleepData&&(identical(other.goal, _this.goal) || other.goal == _this.goal)&&(identical(other.slept, _this.slept) || other.slept == _this.slept)&&(identical(other.quality, _this.quality) || other.quality == _this.quality));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SleepData;
  return Object.hash(runtimeType,_this.goal,_this.slept,_this.quality);
}

@override
String toString() {
  final _this = this as SleepData;
  return 'SleepData(goal: ${_this.goal}, slept: ${_this.slept}, quality: ${_this.quality})';
}


}

/// @nodoc
abstract mixin class $SleepDataCopyWith<$Res>  {
  factory $SleepDataCopyWith(SleepData value, $Res Function(SleepData) _then) = _$SleepDataCopyWithImpl;
@useResult
$Res call({
 int goal, double slept, int quality
});




}
/// @nodoc
class _$SleepDataCopyWithImpl<$Res>
    implements $SleepDataCopyWith<$Res> {
  _$SleepDataCopyWithImpl(this._self, this._then);

  final SleepData _self;
  final $Res Function(SleepData) _then;

/// Create a copy of SleepData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? goal = null,Object? slept = null,Object? quality = null,}) {
  return _then(SleepData(
goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as int,slept: null == slept ? _self.slept : slept // ignore: cast_nullable_to_non_nullable
as double,quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SleepData].
extension SleepDataPatterns on SleepData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SleepData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SleepData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SleepData value)  $default,){
final _that = this;
switch (_that) {
case _SleepData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SleepData value)?  $default,){
final _that = this;
switch (_that) {
case _SleepData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int goal,  double slept,  int quality)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SleepData() when $default != null:
return $default(_that.goal,_that.slept,_that.quality);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int goal,  double slept,  int quality)  $default,) {final _that = this;
switch (_that) {
case _SleepData():
return $default(_that.goal,_that.slept,_that.quality);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int goal,  double slept,  int quality)?  $default,) {final _that = this;
switch (_that) {
case _SleepData() when $default != null:
return $default(_that.goal,_that.slept,_that.quality);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SleepData implements SleepData {
  const _SleepData({this.goal = 8, this.slept = 0, this.quality = 0});
  factory _SleepData.fromJson(Map<String, dynamic> json) => _$SleepDataFromJson(json);

@override@JsonKey() final  int goal;
@override@JsonKey() final  double slept;
@override@JsonKey() final  int quality;

/// Create a copy of SleepData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SleepDataCopyWith<_SleepData> get copyWith => __$SleepDataCopyWithImpl<_SleepData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SleepDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SleepData&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.slept, slept) || other.slept == slept)&&(identical(other.quality, quality) || other.quality == quality));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,goal,slept,quality);
}

@override
String toString() {
    return 'SleepData(goal: $goal, slept: $slept, quality: $quality)';
}


}

/// @nodoc
abstract mixin class _$SleepDataCopyWith<$Res> implements $SleepDataCopyWith<$Res> {
  factory _$SleepDataCopyWith(_SleepData value, $Res Function(_SleepData) _then) = __$SleepDataCopyWithImpl;
@override @useResult
$Res call({
 int goal, double slept, int quality
});




}
/// @nodoc
class __$SleepDataCopyWithImpl<$Res>
    implements _$SleepDataCopyWith<$Res> {
  __$SleepDataCopyWithImpl(this._self, this._then);

  final _SleepData _self;
  final $Res Function(_SleepData) _then;

/// Create a copy of SleepData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? goal = null,Object? slept = null,Object? quality = null,}) {
  return _then(_SleepData(
goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as int,slept: null == slept ? _self.slept : slept // ignore: cast_nullable_to_non_nullable
as double,quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
