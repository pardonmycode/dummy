// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'custom_tracker_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CustomTrackerData {

 String? get name; String? get unit; int get goal; int get current; List<CustomEntry> get entries;
/// Create a copy of CustomTrackerData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomTrackerDataCopyWith<CustomTrackerData> get copyWith => _$CustomTrackerDataCopyWithImpl<CustomTrackerData>(this as CustomTrackerData, _$identity);

  /// Serializes this CustomTrackerData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomTrackerData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomTrackerData&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.goal, _this.goal) || other.goal == _this.goal)&&(identical(other.current, _this.current) || other.current == _this.current)&&const DeepCollectionEquality().equals(other.entries, _this.entries));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomTrackerData;
  return Object.hash(runtimeType,_this.name,_this.unit,_this.goal,_this.current,const DeepCollectionEquality().hash(_this.entries));
}

@override
String toString() {
  final _this = this as CustomTrackerData;
  return 'CustomTrackerData(name: ${_this.name}, unit: ${_this.unit}, goal: ${_this.goal}, current: ${_this.current}, entries: ${_this.entries})';
}


}

/// @nodoc
abstract mixin class $CustomTrackerDataCopyWith<$Res>  {
  factory $CustomTrackerDataCopyWith(CustomTrackerData value, $Res Function(CustomTrackerData) _then) = _$CustomTrackerDataCopyWithImpl;
@useResult
$Res call({
 String? name, String? unit, int goal, int current, List<CustomEntry> entries
});




}
/// @nodoc
class _$CustomTrackerDataCopyWithImpl<$Res>
    implements $CustomTrackerDataCopyWith<$Res> {
  _$CustomTrackerDataCopyWithImpl(this._self, this._then);

  final CustomTrackerData _self;
  final $Res Function(CustomTrackerData) _then;

/// Create a copy of CustomTrackerData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? unit = freezed,Object? goal = null,Object? current = null,Object? entries = null,}) {
  return _then(CustomTrackerData(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as int,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as int,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<CustomEntry>,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomTrackerData].
extension CustomTrackerDataPatterns on CustomTrackerData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomTrackerData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomTrackerData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomTrackerData value)  $default,){
final _that = this;
switch (_that) {
case _CustomTrackerData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomTrackerData value)?  $default,){
final _that = this;
switch (_that) {
case _CustomTrackerData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  String? unit,  int goal,  int current,  List<CustomEntry> entries)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomTrackerData() when $default != null:
return $default(_that.name,_that.unit,_that.goal,_that.current,_that.entries);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  String? unit,  int goal,  int current,  List<CustomEntry> entries)  $default,) {final _that = this;
switch (_that) {
case _CustomTrackerData():
return $default(_that.name,_that.unit,_that.goal,_that.current,_that.entries);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  String? unit,  int goal,  int current,  List<CustomEntry> entries)?  $default,) {final _that = this;
switch (_that) {
case _CustomTrackerData() when $default != null:
return $default(_that.name,_that.unit,_that.goal,_that.current,_that.entries);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomTrackerData implements CustomTrackerData {
  const _CustomTrackerData({this.name, this.unit, this.goal = 100, this.current = 0,  List<CustomEntry> entries = const []}): _entries = entries;
  factory _CustomTrackerData.fromJson(Map<String, dynamic> json) => _$CustomTrackerDataFromJson(json);

@override final  String? name;
@override final  String? unit;
@override@JsonKey() final  int goal;
@override@JsonKey() final  int current;
 final  List<CustomEntry> _entries;
@override@JsonKey() List<CustomEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}


/// Create a copy of CustomTrackerData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomTrackerDataCopyWith<_CustomTrackerData> get copyWith => __$CustomTrackerDataCopyWithImpl<_CustomTrackerData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomTrackerDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomTrackerData&&(identical(other.name, name) || other.name == name)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.current, current) || other.current == current)&&const DeepCollectionEquality().equals(other.entries, _entries));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,unit,goal,current,const DeepCollectionEquality().hash(_entries));
}

@override
String toString() {
    return 'CustomTrackerData(name: $name, unit: $unit, goal: $goal, current: $current, entries: $entries)';
}


}

/// @nodoc
abstract mixin class _$CustomTrackerDataCopyWith<$Res> implements $CustomTrackerDataCopyWith<$Res> {
  factory _$CustomTrackerDataCopyWith(_CustomTrackerData value, $Res Function(_CustomTrackerData) _then) = __$CustomTrackerDataCopyWithImpl;
@override @useResult
$Res call({
 String? name, String? unit, int goal, int current, List<CustomEntry> entries
});




}
/// @nodoc
class __$CustomTrackerDataCopyWithImpl<$Res>
    implements _$CustomTrackerDataCopyWith<$Res> {
  __$CustomTrackerDataCopyWithImpl(this._self, this._then);

  final _CustomTrackerData _self;
  final $Res Function(_CustomTrackerData) _then;

/// Create a copy of CustomTrackerData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? unit = freezed,Object? goal = null,Object? current = null,Object? entries = null,}) {
  return _then(_CustomTrackerData(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as int,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as int,entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<CustomEntry>,
  ));
}


}


/// @nodoc
mixin _$CustomEntry {

 String? get name; int get amount; String get time;
/// Create a copy of CustomEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomEntryCopyWith<CustomEntry> get copyWith => _$CustomEntryCopyWithImpl<CustomEntry>(this as CustomEntry, _$identity);

  /// Serializes this CustomEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomEntry&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.time, _this.time) || other.time == _this.time));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomEntry;
  return Object.hash(runtimeType,_this.name,_this.amount,_this.time);
}

@override
String toString() {
  final _this = this as CustomEntry;
  return 'CustomEntry(name: ${_this.name}, amount: ${_this.amount}, time: ${_this.time})';
}


}

/// @nodoc
abstract mixin class $CustomEntryCopyWith<$Res>  {
  factory $CustomEntryCopyWith(CustomEntry value, $Res Function(CustomEntry) _then) = _$CustomEntryCopyWithImpl;
@useResult
$Res call({
 String? name, int amount, String time
});




}
/// @nodoc
class _$CustomEntryCopyWithImpl<$Res>
    implements $CustomEntryCopyWith<$Res> {
  _$CustomEntryCopyWithImpl(this._self, this._then);

  final CustomEntry _self;
  final $Res Function(CustomEntry) _then;

/// Create a copy of CustomEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? amount = null,Object? time = null,}) {
  return _then(CustomEntry(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomEntry].
extension CustomEntryPatterns on CustomEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomEntry value)  $default,){
final _that = this;
switch (_that) {
case _CustomEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomEntry value)?  $default,){
final _that = this;
switch (_that) {
case _CustomEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  int amount,  String time)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomEntry() when $default != null:
return $default(_that.name,_that.amount,_that.time);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  int amount,  String time)  $default,) {final _that = this;
switch (_that) {
case _CustomEntry():
return $default(_that.name,_that.amount,_that.time);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  int amount,  String time)?  $default,) {final _that = this;
switch (_that) {
case _CustomEntry() when $default != null:
return $default(_that.name,_that.amount,_that.time);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomEntry implements CustomEntry {
  const _CustomEntry({this.name, this.amount = 0, this.time = ''});
  factory _CustomEntry.fromJson(Map<String, dynamic> json) => _$CustomEntryFromJson(json);

@override final  String? name;
@override@JsonKey() final  int amount;
@override@JsonKey() final  String time;

/// Create a copy of CustomEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomEntryCopyWith<_CustomEntry> get copyWith => __$CustomEntryCopyWithImpl<_CustomEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomEntry&&(identical(other.name, name) || other.name == name)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.time, time) || other.time == time));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,amount,time);
}

@override
String toString() {
    return 'CustomEntry(name: $name, amount: $amount, time: $time)';
}


}

/// @nodoc
abstract mixin class _$CustomEntryCopyWith<$Res> implements $CustomEntryCopyWith<$Res> {
  factory _$CustomEntryCopyWith(_CustomEntry value, $Res Function(_CustomEntry) _then) = __$CustomEntryCopyWithImpl;
@override @useResult
$Res call({
 String? name, int amount, String time
});




}
/// @nodoc
class __$CustomEntryCopyWithImpl<$Res>
    implements _$CustomEntryCopyWith<$Res> {
  __$CustomEntryCopyWithImpl(this._self, this._then);

  final _CustomEntry _self;
  final $Res Function(_CustomEntry) _then;

/// Create a copy of CustomEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? amount = null,Object? time = null,}) {
  return _then(_CustomEntry(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
