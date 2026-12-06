// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'medications_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MedicationsData {

 List<Medication> get medications; List<UpcomingDose> get upcoming;
/// Create a copy of MedicationsData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedicationsDataCopyWith<MedicationsData> get copyWith => _$MedicationsDataCopyWithImpl<MedicationsData>(this as MedicationsData, _$identity);

  /// Serializes this MedicationsData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MedicationsData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MedicationsData&&const DeepCollectionEquality().equals(other.medications, _this.medications)&&const DeepCollectionEquality().equals(other.upcoming, _this.upcoming));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MedicationsData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.medications),const DeepCollectionEquality().hash(_this.upcoming));
}

@override
String toString() {
  final _this = this as MedicationsData;
  return 'MedicationsData(medications: ${_this.medications}, upcoming: ${_this.upcoming})';
}


}

/// @nodoc
abstract mixin class $MedicationsDataCopyWith<$Res>  {
  factory $MedicationsDataCopyWith(MedicationsData value, $Res Function(MedicationsData) _then) = _$MedicationsDataCopyWithImpl;
@useResult
$Res call({
 List<Medication> medications, List<UpcomingDose> upcoming
});




}
/// @nodoc
class _$MedicationsDataCopyWithImpl<$Res>
    implements $MedicationsDataCopyWith<$Res> {
  _$MedicationsDataCopyWithImpl(this._self, this._then);

  final MedicationsData _self;
  final $Res Function(MedicationsData) _then;

/// Create a copy of MedicationsData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? medications = null,Object? upcoming = null,}) {
  return _then(MedicationsData(
medications: null == medications ? _self.medications : medications // ignore: cast_nullable_to_non_nullable
as List<Medication>,upcoming: null == upcoming ? _self.upcoming : upcoming // ignore: cast_nullable_to_non_nullable
as List<UpcomingDose>,
  ));
}

}


/// Adds pattern-matching-related methods to [MedicationsData].
extension MedicationsDataPatterns on MedicationsData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MedicationsData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MedicationsData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MedicationsData value)  $default,){
final _that = this;
switch (_that) {
case _MedicationsData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MedicationsData value)?  $default,){
final _that = this;
switch (_that) {
case _MedicationsData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Medication> medications,  List<UpcomingDose> upcoming)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MedicationsData() when $default != null:
return $default(_that.medications,_that.upcoming);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Medication> medications,  List<UpcomingDose> upcoming)  $default,) {final _that = this;
switch (_that) {
case _MedicationsData():
return $default(_that.medications,_that.upcoming);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Medication> medications,  List<UpcomingDose> upcoming)?  $default,) {final _that = this;
switch (_that) {
case _MedicationsData() when $default != null:
return $default(_that.medications,_that.upcoming);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MedicationsData implements MedicationsData {
  const _MedicationsData({ List<Medication> medications = const [],  List<UpcomingDose> upcoming = const []}): _medications = medications,_upcoming = upcoming;
  factory _MedicationsData.fromJson(Map<String, dynamic> json) => _$MedicationsDataFromJson(json);

 final  List<Medication> _medications;
@override@JsonKey() List<Medication> get medications {
  if (_medications is EqualUnmodifiableListView) return _medications;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_medications);
}

 final  List<UpcomingDose> _upcoming;
@override@JsonKey() List<UpcomingDose> get upcoming {
  if (_upcoming is EqualUnmodifiableListView) return _upcoming;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_upcoming);
}


/// Create a copy of MedicationsData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MedicationsDataCopyWith<_MedicationsData> get copyWith => __$MedicationsDataCopyWithImpl<_MedicationsData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MedicationsDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MedicationsData&&const DeepCollectionEquality().equals(other.medications, _medications)&&const DeepCollectionEquality().equals(other.upcoming, _upcoming));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_medications),const DeepCollectionEquality().hash(_upcoming));
}

@override
String toString() {
    return 'MedicationsData(medications: $medications, upcoming: $upcoming)';
}


}

/// @nodoc
abstract mixin class _$MedicationsDataCopyWith<$Res> implements $MedicationsDataCopyWith<$Res> {
  factory _$MedicationsDataCopyWith(_MedicationsData value, $Res Function(_MedicationsData) _then) = __$MedicationsDataCopyWithImpl;
@override @useResult
$Res call({
 List<Medication> medications, List<UpcomingDose> upcoming
});




}
/// @nodoc
class __$MedicationsDataCopyWithImpl<$Res>
    implements _$MedicationsDataCopyWith<$Res> {
  __$MedicationsDataCopyWithImpl(this._self, this._then);

  final _MedicationsData _self;
  final $Res Function(_MedicationsData) _then;

/// Create a copy of MedicationsData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? medications = null,Object? upcoming = null,}) {
  return _then(_MedicationsData(
medications: null == medications ? _self._medications : medications // ignore: cast_nullable_to_non_nullable
as List<Medication>,upcoming: null == upcoming ? _self._upcoming : upcoming // ignore: cast_nullable_to_non_nullable
as List<UpcomingDose>,
  ));
}


}


/// @nodoc
mixin _$Medication {

 String? get name; String get dose; String get time; bool get taken; String get type;
/// Create a copy of Medication
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedicationCopyWith<Medication> get copyWith => _$MedicationCopyWithImpl<Medication>(this as Medication, _$identity);

  /// Serializes this Medication to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Medication;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Medication&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.dose, _this.dose) || other.dose == _this.dose)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.taken, _this.taken) || other.taken == _this.taken)&&(identical(other.type, _this.type) || other.type == _this.type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Medication;
  return Object.hash(runtimeType,_this.name,_this.dose,_this.time,_this.taken,_this.type);
}

@override
String toString() {
  final _this = this as Medication;
  return 'Medication(name: ${_this.name}, dose: ${_this.dose}, time: ${_this.time}, taken: ${_this.taken}, type: ${_this.type})';
}


}

/// @nodoc
abstract mixin class $MedicationCopyWith<$Res>  {
  factory $MedicationCopyWith(Medication value, $Res Function(Medication) _then) = _$MedicationCopyWithImpl;
@useResult
$Res call({
 String? name, String dose, String time, bool taken, String type
});




}
/// @nodoc
class _$MedicationCopyWithImpl<$Res>
    implements $MedicationCopyWith<$Res> {
  _$MedicationCopyWithImpl(this._self, this._then);

  final Medication _self;
  final $Res Function(Medication) _then;

/// Create a copy of Medication
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? dose = null,Object? time = null,Object? taken = null,Object? type = null,}) {
  return _then(Medication(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,dose: null == dose ? _self.dose : dose // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,taken: null == taken ? _self.taken : taken // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Medication].
extension MedicationPatterns on Medication {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Medication value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Medication() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Medication value)  $default,){
final _that = this;
switch (_that) {
case _Medication():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Medication value)?  $default,){
final _that = this;
switch (_that) {
case _Medication() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  String dose,  String time,  bool taken,  String type)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Medication() when $default != null:
return $default(_that.name,_that.dose,_that.time,_that.taken,_that.type);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  String dose,  String time,  bool taken,  String type)  $default,) {final _that = this;
switch (_that) {
case _Medication():
return $default(_that.name,_that.dose,_that.time,_that.taken,_that.type);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  String dose,  String time,  bool taken,  String type)?  $default,) {final _that = this;
switch (_that) {
case _Medication() when $default != null:
return $default(_that.name,_that.dose,_that.time,_that.taken,_that.type);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Medication implements Medication {
  const _Medication({this.name, this.dose = '', this.time = '', this.taken = false, this.type = 'medication'});
  factory _Medication.fromJson(Map<String, dynamic> json) => _$MedicationFromJson(json);

@override final  String? name;
@override@JsonKey() final  String dose;
@override@JsonKey() final  String time;
@override@JsonKey() final  bool taken;
@override@JsonKey() final  String type;

/// Create a copy of Medication
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MedicationCopyWith<_Medication> get copyWith => __$MedicationCopyWithImpl<_Medication>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MedicationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Medication&&(identical(other.name, name) || other.name == name)&&(identical(other.dose, dose) || other.dose == dose)&&(identical(other.time, time) || other.time == time)&&(identical(other.taken, taken) || other.taken == taken)&&(identical(other.type, type) || other.type == type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,dose,time,taken,type);
}

@override
String toString() {
    return 'Medication(name: $name, dose: $dose, time: $time, taken: $taken, type: $type)';
}


}

/// @nodoc
abstract mixin class _$MedicationCopyWith<$Res> implements $MedicationCopyWith<$Res> {
  factory _$MedicationCopyWith(_Medication value, $Res Function(_Medication) _then) = __$MedicationCopyWithImpl;
@override @useResult
$Res call({
 String? name, String dose, String time, bool taken, String type
});




}
/// @nodoc
class __$MedicationCopyWithImpl<$Res>
    implements _$MedicationCopyWith<$Res> {
  __$MedicationCopyWithImpl(this._self, this._then);

  final _Medication _self;
  final $Res Function(_Medication) _then;

/// Create a copy of Medication
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? dose = null,Object? time = null,Object? taken = null,Object? type = null,}) {
  return _then(_Medication(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,dose: null == dose ? _self.dose : dose // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,taken: null == taken ? _self.taken : taken // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$UpcomingDose {

 String? get name; String get time;
/// Create a copy of UpcomingDose
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingDoseCopyWith<UpcomingDose> get copyWith => _$UpcomingDoseCopyWithImpl<UpcomingDose>(this as UpcomingDose, _$identity);

  /// Serializes this UpcomingDose to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpcomingDose;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingDose&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.time, _this.time) || other.time == _this.time));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpcomingDose;
  return Object.hash(runtimeType,_this.name,_this.time);
}

@override
String toString() {
  final _this = this as UpcomingDose;
  return 'UpcomingDose(name: ${_this.name}, time: ${_this.time})';
}


}

/// @nodoc
abstract mixin class $UpcomingDoseCopyWith<$Res>  {
  factory $UpcomingDoseCopyWith(UpcomingDose value, $Res Function(UpcomingDose) _then) = _$UpcomingDoseCopyWithImpl;
@useResult
$Res call({
 String? name, String time
});




}
/// @nodoc
class _$UpcomingDoseCopyWithImpl<$Res>
    implements $UpcomingDoseCopyWith<$Res> {
  _$UpcomingDoseCopyWithImpl(this._self, this._then);

  final UpcomingDose _self;
  final $Res Function(UpcomingDose) _then;

/// Create a copy of UpcomingDose
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? time = null,}) {
  return _then(UpcomingDose(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [UpcomingDose].
extension UpcomingDosePatterns on UpcomingDose {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingDose value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingDose() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingDose value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingDose():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingDose value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingDose() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  String time)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingDose() when $default != null:
return $default(_that.name,_that.time);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  String time)  $default,) {final _that = this;
switch (_that) {
case _UpcomingDose():
return $default(_that.name,_that.time);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  String time)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingDose() when $default != null:
return $default(_that.name,_that.time);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpcomingDose implements UpcomingDose {
  const _UpcomingDose({this.name, this.time = ''});
  factory _UpcomingDose.fromJson(Map<String, dynamic> json) => _$UpcomingDoseFromJson(json);

@override final  String? name;
@override@JsonKey() final  String time;

/// Create a copy of UpcomingDose
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingDoseCopyWith<_UpcomingDose> get copyWith => __$UpcomingDoseCopyWithImpl<_UpcomingDose>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpcomingDoseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingDose&&(identical(other.name, name) || other.name == name)&&(identical(other.time, time) || other.time == time));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,time);
}

@override
String toString() {
    return 'UpcomingDose(name: $name, time: $time)';
}


}

/// @nodoc
abstract mixin class _$UpcomingDoseCopyWith<$Res> implements $UpcomingDoseCopyWith<$Res> {
  factory _$UpcomingDoseCopyWith(_UpcomingDose value, $Res Function(_UpcomingDose) _then) = __$UpcomingDoseCopyWithImpl;
@override @useResult
$Res call({
 String? name, String time
});




}
/// @nodoc
class __$UpcomingDoseCopyWithImpl<$Res>
    implements _$UpcomingDoseCopyWith<$Res> {
  __$UpcomingDoseCopyWithImpl(this._self, this._then);

  final _UpcomingDose _self;
  final $Res Function(_UpcomingDose) _then;

/// Create a copy of UpcomingDose
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? time = null,}) {
  return _then(_UpcomingDose(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
