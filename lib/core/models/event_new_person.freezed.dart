// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_new_person.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EventNewPerson {

 String get relationshipTypeId;/// Left out, an age that fits the relationship type.
 int? get age;
/// Create a copy of EventNewPerson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventNewPersonCopyWith<EventNewPerson> get copyWith => _$EventNewPersonCopyWithImpl<EventNewPerson>(this as EventNewPerson, _$identity);

  /// Serializes this EventNewPerson to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventNewPerson&&(identical(other.relationshipTypeId, relationshipTypeId) || other.relationshipTypeId == relationshipTypeId)&&(identical(other.age, age) || other.age == age));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,relationshipTypeId,age);

@override
String toString() {
  return 'EventNewPerson(relationshipTypeId: $relationshipTypeId, age: $age)';
}


}

/// @nodoc
abstract mixin class $EventNewPersonCopyWith<$Res>  {
  factory $EventNewPersonCopyWith(EventNewPerson value, $Res Function(EventNewPerson) _then) = _$EventNewPersonCopyWithImpl;
@useResult
$Res call({
 String relationshipTypeId, int? age
});




}
/// @nodoc
class _$EventNewPersonCopyWithImpl<$Res>
    implements $EventNewPersonCopyWith<$Res> {
  _$EventNewPersonCopyWithImpl(this._self, this._then);

  final EventNewPerson _self;
  final $Res Function(EventNewPerson) _then;

/// Create a copy of EventNewPerson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? relationshipTypeId = null,Object? age = freezed,}) {
  return _then(_self.copyWith(
relationshipTypeId: null == relationshipTypeId ? _self.relationshipTypeId : relationshipTypeId // ignore: cast_nullable_to_non_nullable
as String,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [EventNewPerson].
extension EventNewPersonPatterns on EventNewPerson {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventNewPerson value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventNewPerson() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventNewPerson value)  $default,){
final _that = this;
switch (_that) {
case _EventNewPerson():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventNewPerson value)?  $default,){
final _that = this;
switch (_that) {
case _EventNewPerson() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String relationshipTypeId,  int? age)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventNewPerson() when $default != null:
return $default(_that.relationshipTypeId,_that.age);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String relationshipTypeId,  int? age)  $default,) {final _that = this;
switch (_that) {
case _EventNewPerson():
return $default(_that.relationshipTypeId,_that.age);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String relationshipTypeId,  int? age)?  $default,) {final _that = this;
switch (_that) {
case _EventNewPerson() when $default != null:
return $default(_that.relationshipTypeId,_that.age);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventNewPerson implements EventNewPerson {
  const _EventNewPerson({required this.relationshipTypeId, this.age});
  factory _EventNewPerson.fromJson(Map<String, dynamic> json) => _$EventNewPersonFromJson(json);

@override final  String relationshipTypeId;
/// Left out, an age that fits the relationship type.
@override final  int? age;

/// Create a copy of EventNewPerson
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventNewPersonCopyWith<_EventNewPerson> get copyWith => __$EventNewPersonCopyWithImpl<_EventNewPerson>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventNewPersonToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventNewPerson&&(identical(other.relationshipTypeId, relationshipTypeId) || other.relationshipTypeId == relationshipTypeId)&&(identical(other.age, age) || other.age == age));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,relationshipTypeId,age);

@override
String toString() {
  return 'EventNewPerson(relationshipTypeId: $relationshipTypeId, age: $age)';
}


}

/// @nodoc
abstract mixin class _$EventNewPersonCopyWith<$Res> implements $EventNewPersonCopyWith<$Res> {
  factory _$EventNewPersonCopyWith(_EventNewPerson value, $Res Function(_EventNewPerson) _then) = __$EventNewPersonCopyWithImpl;
@override @useResult
$Res call({
 String relationshipTypeId, int? age
});




}
/// @nodoc
class __$EventNewPersonCopyWithImpl<$Res>
    implements _$EventNewPersonCopyWith<$Res> {
  __$EventNewPersonCopyWithImpl(this._self, this._then);

  final _EventNewPerson _self;
  final $Res Function(_EventNewPerson) _then;

/// Create a copy of EventNewPerson
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? relationshipTypeId = null,Object? age = freezed,}) {
  return _then(_EventNewPerson(
relationshipTypeId: null == relationshipTypeId ? _self.relationshipTypeId : relationshipTypeId // ignore: cast_nullable_to_non_nullable
as String,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
