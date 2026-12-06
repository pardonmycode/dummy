// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'briefing_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BriefingData {

 String get summary; String get weather; List<BriefingItem> get appointments; List<BriefingItem> get tasks; List<BriefingItem> get news;
/// Create a copy of BriefingData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BriefingDataCopyWith<BriefingData> get copyWith => _$BriefingDataCopyWithImpl<BriefingData>(this as BriefingData, _$identity);

  /// Serializes this BriefingData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BriefingData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BriefingData&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.weather, _this.weather) || other.weather == _this.weather)&&const DeepCollectionEquality().equals(other.appointments, _this.appointments)&&const DeepCollectionEquality().equals(other.tasks, _this.tasks)&&const DeepCollectionEquality().equals(other.news, _this.news));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BriefingData;
  return Object.hash(runtimeType,_this.summary,_this.weather,const DeepCollectionEquality().hash(_this.appointments),const DeepCollectionEquality().hash(_this.tasks),const DeepCollectionEquality().hash(_this.news));
}

@override
String toString() {
  final _this = this as BriefingData;
  return 'BriefingData(summary: ${_this.summary}, weather: ${_this.weather}, appointments: ${_this.appointments}, tasks: ${_this.tasks}, news: ${_this.news})';
}


}

/// @nodoc
abstract mixin class $BriefingDataCopyWith<$Res>  {
  factory $BriefingDataCopyWith(BriefingData value, $Res Function(BriefingData) _then) = _$BriefingDataCopyWithImpl;
@useResult
$Res call({
 String summary, String weather, List<BriefingItem> appointments, List<BriefingItem> tasks, List<BriefingItem> news
});




}
/// @nodoc
class _$BriefingDataCopyWithImpl<$Res>
    implements $BriefingDataCopyWith<$Res> {
  _$BriefingDataCopyWithImpl(this._self, this._then);

  final BriefingData _self;
  final $Res Function(BriefingData) _then;

/// Create a copy of BriefingData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = null,Object? weather = null,Object? appointments = null,Object? tasks = null,Object? news = null,}) {
  return _then(BriefingData(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,weather: null == weather ? _self.weather : weather // ignore: cast_nullable_to_non_nullable
as String,appointments: null == appointments ? _self.appointments : appointments // ignore: cast_nullable_to_non_nullable
as List<BriefingItem>,tasks: null == tasks ? _self.tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<BriefingItem>,news: null == news ? _self.news : news // ignore: cast_nullable_to_non_nullable
as List<BriefingItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [BriefingData].
extension BriefingDataPatterns on BriefingData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BriefingData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BriefingData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BriefingData value)  $default,){
final _that = this;
switch (_that) {
case _BriefingData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BriefingData value)?  $default,){
final _that = this;
switch (_that) {
case _BriefingData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String summary,  String weather,  List<BriefingItem> appointments,  List<BriefingItem> tasks,  List<BriefingItem> news)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BriefingData() when $default != null:
return $default(_that.summary,_that.weather,_that.appointments,_that.tasks,_that.news);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String summary,  String weather,  List<BriefingItem> appointments,  List<BriefingItem> tasks,  List<BriefingItem> news)  $default,) {final _that = this;
switch (_that) {
case _BriefingData():
return $default(_that.summary,_that.weather,_that.appointments,_that.tasks,_that.news);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String summary,  String weather,  List<BriefingItem> appointments,  List<BriefingItem> tasks,  List<BriefingItem> news)?  $default,) {final _that = this;
switch (_that) {
case _BriefingData() when $default != null:
return $default(_that.summary,_that.weather,_that.appointments,_that.tasks,_that.news);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BriefingData implements BriefingData {
  const _BriefingData({this.summary = '', this.weather = '',  List<BriefingItem> appointments = const [],  List<BriefingItem> tasks = const [],  List<BriefingItem> news = const []}): _appointments = appointments,_tasks = tasks,_news = news;
  factory _BriefingData.fromJson(Map<String, dynamic> json) => _$BriefingDataFromJson(json);

@override@JsonKey() final  String summary;
@override@JsonKey() final  String weather;
 final  List<BriefingItem> _appointments;
@override@JsonKey() List<BriefingItem> get appointments {
  if (_appointments is EqualUnmodifiableListView) return _appointments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_appointments);
}

 final  List<BriefingItem> _tasks;
@override@JsonKey() List<BriefingItem> get tasks {
  if (_tasks is EqualUnmodifiableListView) return _tasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tasks);
}

 final  List<BriefingItem> _news;
@override@JsonKey() List<BriefingItem> get news {
  if (_news is EqualUnmodifiableListView) return _news;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_news);
}


/// Create a copy of BriefingData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BriefingDataCopyWith<_BriefingData> get copyWith => __$BriefingDataCopyWithImpl<_BriefingData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BriefingDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BriefingData&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.weather, weather) || other.weather == weather)&&const DeepCollectionEquality().equals(other.appointments, _appointments)&&const DeepCollectionEquality().equals(other.tasks, _tasks)&&const DeepCollectionEquality().equals(other.news, _news));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,summary,weather,const DeepCollectionEquality().hash(_appointments),const DeepCollectionEquality().hash(_tasks),const DeepCollectionEquality().hash(_news));
}

@override
String toString() {
    return 'BriefingData(summary: $summary, weather: $weather, appointments: $appointments, tasks: $tasks, news: $news)';
}


}

/// @nodoc
abstract mixin class _$BriefingDataCopyWith<$Res> implements $BriefingDataCopyWith<$Res> {
  factory _$BriefingDataCopyWith(_BriefingData value, $Res Function(_BriefingData) _then) = __$BriefingDataCopyWithImpl;
@override @useResult
$Res call({
 String summary, String weather, List<BriefingItem> appointments, List<BriefingItem> tasks, List<BriefingItem> news
});




}
/// @nodoc
class __$BriefingDataCopyWithImpl<$Res>
    implements _$BriefingDataCopyWith<$Res> {
  __$BriefingDataCopyWithImpl(this._self, this._then);

  final _BriefingData _self;
  final $Res Function(_BriefingData) _then;

/// Create a copy of BriefingData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = null,Object? weather = null,Object? appointments = null,Object? tasks = null,Object? news = null,}) {
  return _then(_BriefingData(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,weather: null == weather ? _self.weather : weather // ignore: cast_nullable_to_non_nullable
as String,appointments: null == appointments ? _self._appointments : appointments // ignore: cast_nullable_to_non_nullable
as List<BriefingItem>,tasks: null == tasks ? _self._tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<BriefingItem>,news: null == news ? _self._news : news // ignore: cast_nullable_to_non_nullable
as List<BriefingItem>,
  ));
}


}


/// @nodoc
mixin _$BriefingItem {

 String? get title; String? get headline;
/// Create a copy of BriefingItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BriefingItemCopyWith<BriefingItem> get copyWith => _$BriefingItemCopyWithImpl<BriefingItem>(this as BriefingItem, _$identity);

  /// Serializes this BriefingItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BriefingItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BriefingItem&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.headline, _this.headline) || other.headline == _this.headline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BriefingItem;
  return Object.hash(runtimeType,_this.title,_this.headline);
}

@override
String toString() {
  final _this = this as BriefingItem;
  return 'BriefingItem(title: ${_this.title}, headline: ${_this.headline})';
}


}

/// @nodoc
abstract mixin class $BriefingItemCopyWith<$Res>  {
  factory $BriefingItemCopyWith(BriefingItem value, $Res Function(BriefingItem) _then) = _$BriefingItemCopyWithImpl;
@useResult
$Res call({
 String? title, String? headline
});




}
/// @nodoc
class _$BriefingItemCopyWithImpl<$Res>
    implements $BriefingItemCopyWith<$Res> {
  _$BriefingItemCopyWithImpl(this._self, this._then);

  final BriefingItem _self;
  final $Res Function(BriefingItem) _then;

/// Create a copy of BriefingItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? headline = freezed,}) {
  return _then(BriefingItem(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,headline: freezed == headline ? _self.headline : headline // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BriefingItem].
extension BriefingItemPatterns on BriefingItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BriefingItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BriefingItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BriefingItem value)  $default,){
final _that = this;
switch (_that) {
case _BriefingItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BriefingItem value)?  $default,){
final _that = this;
switch (_that) {
case _BriefingItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? title,  String? headline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BriefingItem() when $default != null:
return $default(_that.title,_that.headline);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? title,  String? headline)  $default,) {final _that = this;
switch (_that) {
case _BriefingItem():
return $default(_that.title,_that.headline);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? title,  String? headline)?  $default,) {final _that = this;
switch (_that) {
case _BriefingItem() when $default != null:
return $default(_that.title,_that.headline);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BriefingItem implements BriefingItem {
  const _BriefingItem({this.title, this.headline});
  factory _BriefingItem.fromJson(Map<String, dynamic> json) => _$BriefingItemFromJson(json);

@override final  String? title;
@override final  String? headline;

/// Create a copy of BriefingItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BriefingItemCopyWith<_BriefingItem> get copyWith => __$BriefingItemCopyWithImpl<_BriefingItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BriefingItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BriefingItem&&(identical(other.title, title) || other.title == title)&&(identical(other.headline, headline) || other.headline == headline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,headline);
}

@override
String toString() {
    return 'BriefingItem(title: $title, headline: $headline)';
}


}

/// @nodoc
abstract mixin class _$BriefingItemCopyWith<$Res> implements $BriefingItemCopyWith<$Res> {
  factory _$BriefingItemCopyWith(_BriefingItem value, $Res Function(_BriefingItem) _then) = __$BriefingItemCopyWithImpl;
@override @useResult
$Res call({
 String? title, String? headline
});




}
/// @nodoc
class __$BriefingItemCopyWithImpl<$Res>
    implements _$BriefingItemCopyWith<$Res> {
  __$BriefingItemCopyWithImpl(this._self, this._then);

  final _BriefingItem _self;
  final $Res Function(_BriefingItem) _then;

/// Create a copy of BriefingItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? headline = freezed,}) {
  return _then(_BriefingItem(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,headline: freezed == headline ? _self.headline : headline // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
