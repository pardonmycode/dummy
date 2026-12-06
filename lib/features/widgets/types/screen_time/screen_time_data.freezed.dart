// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'screen_time_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScreenTimeData {

 int get total; int get goal; List<AppUsage> get apps;
/// Create a copy of ScreenTimeData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScreenTimeDataCopyWith<ScreenTimeData> get copyWith => _$ScreenTimeDataCopyWithImpl<ScreenTimeData>(this as ScreenTimeData, _$identity);

  /// Serializes this ScreenTimeData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScreenTimeData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScreenTimeData&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.goal, _this.goal) || other.goal == _this.goal)&&const DeepCollectionEquality().equals(other.apps, _this.apps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScreenTimeData;
  return Object.hash(runtimeType,_this.total,_this.goal,const DeepCollectionEquality().hash(_this.apps));
}

@override
String toString() {
  final _this = this as ScreenTimeData;
  return 'ScreenTimeData(total: ${_this.total}, goal: ${_this.goal}, apps: ${_this.apps})';
}


}

/// @nodoc
abstract mixin class $ScreenTimeDataCopyWith<$Res>  {
  factory $ScreenTimeDataCopyWith(ScreenTimeData value, $Res Function(ScreenTimeData) _then) = _$ScreenTimeDataCopyWithImpl;
@useResult
$Res call({
 int total, int goal, List<AppUsage> apps
});




}
/// @nodoc
class _$ScreenTimeDataCopyWithImpl<$Res>
    implements $ScreenTimeDataCopyWith<$Res> {
  _$ScreenTimeDataCopyWithImpl(this._self, this._then);

  final ScreenTimeData _self;
  final $Res Function(ScreenTimeData) _then;

/// Create a copy of ScreenTimeData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? goal = null,Object? apps = null,}) {
  return _then(ScreenTimeData(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as int,apps: null == apps ? _self.apps : apps // ignore: cast_nullable_to_non_nullable
as List<AppUsage>,
  ));
}

}


/// Adds pattern-matching-related methods to [ScreenTimeData].
extension ScreenTimeDataPatterns on ScreenTimeData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScreenTimeData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScreenTimeData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScreenTimeData value)  $default,){
final _that = this;
switch (_that) {
case _ScreenTimeData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScreenTimeData value)?  $default,){
final _that = this;
switch (_that) {
case _ScreenTimeData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int total,  int goal,  List<AppUsage> apps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScreenTimeData() when $default != null:
return $default(_that.total,_that.goal,_that.apps);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int total,  int goal,  List<AppUsage> apps)  $default,) {final _that = this;
switch (_that) {
case _ScreenTimeData():
return $default(_that.total,_that.goal,_that.apps);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int total,  int goal,  List<AppUsage> apps)?  $default,) {final _that = this;
switch (_that) {
case _ScreenTimeData() when $default != null:
return $default(_that.total,_that.goal,_that.apps);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScreenTimeData implements ScreenTimeData {
  const _ScreenTimeData({this.total = 0, this.goal = 480,  List<AppUsage> apps = const []}): _apps = apps;
  factory _ScreenTimeData.fromJson(Map<String, dynamic> json) => _$ScreenTimeDataFromJson(json);

@override@JsonKey() final  int total;
@override@JsonKey() final  int goal;
 final  List<AppUsage> _apps;
@override@JsonKey() List<AppUsage> get apps {
  if (_apps is EqualUnmodifiableListView) return _apps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_apps);
}


/// Create a copy of ScreenTimeData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScreenTimeDataCopyWith<_ScreenTimeData> get copyWith => __$ScreenTimeDataCopyWithImpl<_ScreenTimeData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScreenTimeDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScreenTimeData&&(identical(other.total, total) || other.total == total)&&(identical(other.goal, goal) || other.goal == goal)&&const DeepCollectionEquality().equals(other.apps, _apps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,total,goal,const DeepCollectionEquality().hash(_apps));
}

@override
String toString() {
    return 'ScreenTimeData(total: $total, goal: $goal, apps: $apps)';
}


}

/// @nodoc
abstract mixin class _$ScreenTimeDataCopyWith<$Res> implements $ScreenTimeDataCopyWith<$Res> {
  factory _$ScreenTimeDataCopyWith(_ScreenTimeData value, $Res Function(_ScreenTimeData) _then) = __$ScreenTimeDataCopyWithImpl;
@override @useResult
$Res call({
 int total, int goal, List<AppUsage> apps
});




}
/// @nodoc
class __$ScreenTimeDataCopyWithImpl<$Res>
    implements _$ScreenTimeDataCopyWith<$Res> {
  __$ScreenTimeDataCopyWithImpl(this._self, this._then);

  final _ScreenTimeData _self;
  final $Res Function(_ScreenTimeData) _then;

/// Create a copy of ScreenTimeData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? goal = null,Object? apps = null,}) {
  return _then(_ScreenTimeData(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as int,apps: null == apps ? _self._apps : apps // ignore: cast_nullable_to_non_nullable
as List<AppUsage>,
  ));
}


}


/// @nodoc
mixin _$AppUsage {

 String? get name; int get minutes;
/// Create a copy of AppUsage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUsageCopyWith<AppUsage> get copyWith => _$AppUsageCopyWithImpl<AppUsage>(this as AppUsage, _$identity);

  /// Serializes this AppUsage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppUsage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUsage&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.minutes, _this.minutes) || other.minutes == _this.minutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppUsage;
  return Object.hash(runtimeType,_this.name,_this.minutes);
}

@override
String toString() {
  final _this = this as AppUsage;
  return 'AppUsage(name: ${_this.name}, minutes: ${_this.minutes})';
}


}

/// @nodoc
abstract mixin class $AppUsageCopyWith<$Res>  {
  factory $AppUsageCopyWith(AppUsage value, $Res Function(AppUsage) _then) = _$AppUsageCopyWithImpl;
@useResult
$Res call({
 String? name, int minutes
});




}
/// @nodoc
class _$AppUsageCopyWithImpl<$Res>
    implements $AppUsageCopyWith<$Res> {
  _$AppUsageCopyWithImpl(this._self, this._then);

  final AppUsage _self;
  final $Res Function(AppUsage) _then;

/// Create a copy of AppUsage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? minutes = null,}) {
  return _then(AppUsage(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,minutes: null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AppUsage].
extension AppUsagePatterns on AppUsage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppUsage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppUsage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppUsage value)  $default,){
final _that = this;
switch (_that) {
case _AppUsage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppUsage value)?  $default,){
final _that = this;
switch (_that) {
case _AppUsage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  int minutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppUsage() when $default != null:
return $default(_that.name,_that.minutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  int minutes)  $default,) {final _that = this;
switch (_that) {
case _AppUsage():
return $default(_that.name,_that.minutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  int minutes)?  $default,) {final _that = this;
switch (_that) {
case _AppUsage() when $default != null:
return $default(_that.name,_that.minutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppUsage implements AppUsage {
  const _AppUsage({this.name, this.minutes = 0});
  factory _AppUsage.fromJson(Map<String, dynamic> json) => _$AppUsageFromJson(json);

@override final  String? name;
@override@JsonKey() final  int minutes;

/// Create a copy of AppUsage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppUsageCopyWith<_AppUsage> get copyWith => __$AppUsageCopyWithImpl<_AppUsage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppUsageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppUsage&&(identical(other.name, name) || other.name == name)&&(identical(other.minutes, minutes) || other.minutes == minutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,minutes);
}

@override
String toString() {
    return 'AppUsage(name: $name, minutes: $minutes)';
}


}

/// @nodoc
abstract mixin class _$AppUsageCopyWith<$Res> implements $AppUsageCopyWith<$Res> {
  factory _$AppUsageCopyWith(_AppUsage value, $Res Function(_AppUsage) _then) = __$AppUsageCopyWithImpl;
@override @useResult
$Res call({
 String? name, int minutes
});




}
/// @nodoc
class __$AppUsageCopyWithImpl<$Res>
    implements _$AppUsageCopyWith<$Res> {
  __$AppUsageCopyWithImpl(this._self, this._then);

  final _AppUsage _self;
  final $Res Function(_AppUsage) _then;

/// Create a copy of AppUsage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? minutes = null,}) {
  return _then(_AppUsage(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,minutes: null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
