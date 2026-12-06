// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'distance_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DistanceData {

 int get goal; int get distance; List<DistanceActivity> get activities;
/// Create a copy of DistanceData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DistanceDataCopyWith<DistanceData> get copyWith => _$DistanceDataCopyWithImpl<DistanceData>(this as DistanceData, _$identity);

  /// Serializes this DistanceData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DistanceData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DistanceData&&(identical(other.goal, _this.goal) || other.goal == _this.goal)&&(identical(other.distance, _this.distance) || other.distance == _this.distance)&&const DeepCollectionEquality().equals(other.activities, _this.activities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DistanceData;
  return Object.hash(runtimeType,_this.goal,_this.distance,const DeepCollectionEquality().hash(_this.activities));
}

@override
String toString() {
  final _this = this as DistanceData;
  return 'DistanceData(goal: ${_this.goal}, distance: ${_this.distance}, activities: ${_this.activities})';
}


}

/// @nodoc
abstract mixin class $DistanceDataCopyWith<$Res>  {
  factory $DistanceDataCopyWith(DistanceData value, $Res Function(DistanceData) _then) = _$DistanceDataCopyWithImpl;
@useResult
$Res call({
 int goal, int distance, List<DistanceActivity> activities
});




}
/// @nodoc
class _$DistanceDataCopyWithImpl<$Res>
    implements $DistanceDataCopyWith<$Res> {
  _$DistanceDataCopyWithImpl(this._self, this._then);

  final DistanceData _self;
  final $Res Function(DistanceData) _then;

/// Create a copy of DistanceData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? goal = null,Object? distance = null,Object? activities = null,}) {
  return _then(DistanceData(
goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as int,distance: null == distance ? _self.distance : distance // ignore: cast_nullable_to_non_nullable
as int,activities: null == activities ? _self.activities : activities // ignore: cast_nullable_to_non_nullable
as List<DistanceActivity>,
  ));
}

}


/// Adds pattern-matching-related methods to [DistanceData].
extension DistanceDataPatterns on DistanceData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DistanceData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DistanceData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DistanceData value)  $default,){
final _that = this;
switch (_that) {
case _DistanceData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DistanceData value)?  $default,){
final _that = this;
switch (_that) {
case _DistanceData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int goal,  int distance,  List<DistanceActivity> activities)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DistanceData() when $default != null:
return $default(_that.goal,_that.distance,_that.activities);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int goal,  int distance,  List<DistanceActivity> activities)  $default,) {final _that = this;
switch (_that) {
case _DistanceData():
return $default(_that.goal,_that.distance,_that.activities);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int goal,  int distance,  List<DistanceActivity> activities)?  $default,) {final _that = this;
switch (_that) {
case _DistanceData() when $default != null:
return $default(_that.goal,_that.distance,_that.activities);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DistanceData implements DistanceData {
  const _DistanceData({this.goal = 10000, this.distance = 0,  List<DistanceActivity> activities = const []}): _activities = activities;
  factory _DistanceData.fromJson(Map<String, dynamic> json) => _$DistanceDataFromJson(json);

@override@JsonKey() final  int goal;
@override@JsonKey() final  int distance;
 final  List<DistanceActivity> _activities;
@override@JsonKey() List<DistanceActivity> get activities {
  if (_activities is EqualUnmodifiableListView) return _activities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activities);
}


/// Create a copy of DistanceData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DistanceDataCopyWith<_DistanceData> get copyWith => __$DistanceDataCopyWithImpl<_DistanceData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DistanceDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DistanceData&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.distance, distance) || other.distance == distance)&&const DeepCollectionEquality().equals(other.activities, _activities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,goal,distance,const DeepCollectionEquality().hash(_activities));
}

@override
String toString() {
    return 'DistanceData(goal: $goal, distance: $distance, activities: $activities)';
}


}

/// @nodoc
abstract mixin class _$DistanceDataCopyWith<$Res> implements $DistanceDataCopyWith<$Res> {
  factory _$DistanceDataCopyWith(_DistanceData value, $Res Function(_DistanceData) _then) = __$DistanceDataCopyWithImpl;
@override @useResult
$Res call({
 int goal, int distance, List<DistanceActivity> activities
});




}
/// @nodoc
class __$DistanceDataCopyWithImpl<$Res>
    implements _$DistanceDataCopyWith<$Res> {
  __$DistanceDataCopyWithImpl(this._self, this._then);

  final _DistanceData _self;
  final $Res Function(_DistanceData) _then;

/// Create a copy of DistanceData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? goal = null,Object? distance = null,Object? activities = null,}) {
  return _then(_DistanceData(
goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as int,distance: null == distance ? _self.distance : distance // ignore: cast_nullable_to_non_nullable
as int,activities: null == activities ? _self._activities : activities // ignore: cast_nullable_to_non_nullable
as List<DistanceActivity>,
  ));
}


}


/// @nodoc
mixin _$DistanceActivity {

 String? get name; int get distance; String get time;
/// Create a copy of DistanceActivity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DistanceActivityCopyWith<DistanceActivity> get copyWith => _$DistanceActivityCopyWithImpl<DistanceActivity>(this as DistanceActivity, _$identity);

  /// Serializes this DistanceActivity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DistanceActivity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DistanceActivity&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.distance, _this.distance) || other.distance == _this.distance)&&(identical(other.time, _this.time) || other.time == _this.time));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DistanceActivity;
  return Object.hash(runtimeType,_this.name,_this.distance,_this.time);
}

@override
String toString() {
  final _this = this as DistanceActivity;
  return 'DistanceActivity(name: ${_this.name}, distance: ${_this.distance}, time: ${_this.time})';
}


}

/// @nodoc
abstract mixin class $DistanceActivityCopyWith<$Res>  {
  factory $DistanceActivityCopyWith(DistanceActivity value, $Res Function(DistanceActivity) _then) = _$DistanceActivityCopyWithImpl;
@useResult
$Res call({
 String? name, int distance, String time
});




}
/// @nodoc
class _$DistanceActivityCopyWithImpl<$Res>
    implements $DistanceActivityCopyWith<$Res> {
  _$DistanceActivityCopyWithImpl(this._self, this._then);

  final DistanceActivity _self;
  final $Res Function(DistanceActivity) _then;

/// Create a copy of DistanceActivity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? distance = null,Object? time = null,}) {
  return _then(DistanceActivity(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,distance: null == distance ? _self.distance : distance // ignore: cast_nullable_to_non_nullable
as int,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DistanceActivity].
extension DistanceActivityPatterns on DistanceActivity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DistanceActivity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DistanceActivity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DistanceActivity value)  $default,){
final _that = this;
switch (_that) {
case _DistanceActivity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DistanceActivity value)?  $default,){
final _that = this;
switch (_that) {
case _DistanceActivity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  int distance,  String time)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DistanceActivity() when $default != null:
return $default(_that.name,_that.distance,_that.time);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  int distance,  String time)  $default,) {final _that = this;
switch (_that) {
case _DistanceActivity():
return $default(_that.name,_that.distance,_that.time);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  int distance,  String time)?  $default,) {final _that = this;
switch (_that) {
case _DistanceActivity() when $default != null:
return $default(_that.name,_that.distance,_that.time);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DistanceActivity implements DistanceActivity {
  const _DistanceActivity({this.name, this.distance = 0, this.time = ''});
  factory _DistanceActivity.fromJson(Map<String, dynamic> json) => _$DistanceActivityFromJson(json);

@override final  String? name;
@override@JsonKey() final  int distance;
@override@JsonKey() final  String time;

/// Create a copy of DistanceActivity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DistanceActivityCopyWith<_DistanceActivity> get copyWith => __$DistanceActivityCopyWithImpl<_DistanceActivity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DistanceActivityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DistanceActivity&&(identical(other.name, name) || other.name == name)&&(identical(other.distance, distance) || other.distance == distance)&&(identical(other.time, time) || other.time == time));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,distance,time);
}

@override
String toString() {
    return 'DistanceActivity(name: $name, distance: $distance, time: $time)';
}


}

/// @nodoc
abstract mixin class _$DistanceActivityCopyWith<$Res> implements $DistanceActivityCopyWith<$Res> {
  factory _$DistanceActivityCopyWith(_DistanceActivity value, $Res Function(_DistanceActivity) _then) = __$DistanceActivityCopyWithImpl;
@override @useResult
$Res call({
 String? name, int distance, String time
});




}
/// @nodoc
class __$DistanceActivityCopyWithImpl<$Res>
    implements _$DistanceActivityCopyWith<$Res> {
  __$DistanceActivityCopyWithImpl(this._self, this._then);

  final _DistanceActivity _self;
  final $Res Function(_DistanceActivity) _then;

/// Create a copy of DistanceActivity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? distance = null,Object? time = null,}) {
  return _then(_DistanceActivity(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,distance: null == distance ? _self.distance : distance // ignore: cast_nullable_to_non_nullable
as int,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
