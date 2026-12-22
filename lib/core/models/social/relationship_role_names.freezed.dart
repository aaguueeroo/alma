// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'relationship_role_names.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RelationshipRoleNames {

 String get male; String get female; String get neutral;
/// Create a copy of RelationshipRoleNames
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RelationshipRoleNamesCopyWith<RelationshipRoleNames> get copyWith => _$RelationshipRoleNamesCopyWithImpl<RelationshipRoleNames>(this as RelationshipRoleNames, _$identity);

  /// Serializes this RelationshipRoleNames to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RelationshipRoleNames&&(identical(other.male, male) || other.male == male)&&(identical(other.female, female) || other.female == female)&&(identical(other.neutral, neutral) || other.neutral == neutral));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,male,female,neutral);

@override
String toString() {
  return 'RelationshipRoleNames(male: $male, female: $female, neutral: $neutral)';
}


}

/// @nodoc
abstract mixin class $RelationshipRoleNamesCopyWith<$Res>  {
  factory $RelationshipRoleNamesCopyWith(RelationshipRoleNames value, $Res Function(RelationshipRoleNames) _then) = _$RelationshipRoleNamesCopyWithImpl;
@useResult
$Res call({
 String male, String female, String neutral
});




}
/// @nodoc
class _$RelationshipRoleNamesCopyWithImpl<$Res>
    implements $RelationshipRoleNamesCopyWith<$Res> {
  _$RelationshipRoleNamesCopyWithImpl(this._self, this._then);

  final RelationshipRoleNames _self;
  final $Res Function(RelationshipRoleNames) _then;

/// Create a copy of RelationshipRoleNames
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? male = null,Object? female = null,Object? neutral = null,}) {
  return _then(_self.copyWith(
male: null == male ? _self.male : male // ignore: cast_nullable_to_non_nullable
as String,female: null == female ? _self.female : female // ignore: cast_nullable_to_non_nullable
as String,neutral: null == neutral ? _self.neutral : neutral // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RelationshipRoleNames].
extension RelationshipRoleNamesPatterns on RelationshipRoleNames {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RelationshipRoleNames value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RelationshipRoleNames() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RelationshipRoleNames value)  $default,){
final _that = this;
switch (_that) {
case _RelationshipRoleNames():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RelationshipRoleNames value)?  $default,){
final _that = this;
switch (_that) {
case _RelationshipRoleNames() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String male,  String female,  String neutral)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RelationshipRoleNames() when $default != null:
return $default(_that.male,_that.female,_that.neutral);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String male,  String female,  String neutral)  $default,) {final _that = this;
switch (_that) {
case _RelationshipRoleNames():
return $default(_that.male,_that.female,_that.neutral);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String male,  String female,  String neutral)?  $default,) {final _that = this;
switch (_that) {
case _RelationshipRoleNames() when $default != null:
return $default(_that.male,_that.female,_that.neutral);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RelationshipRoleNames extends RelationshipRoleNames {
  const _RelationshipRoleNames({required this.male, required this.female, required this.neutral}): super._();
  factory _RelationshipRoleNames.fromJson(Map<String, dynamic> json) => _$RelationshipRoleNamesFromJson(json);

@override final  String male;
@override final  String female;
@override final  String neutral;

/// Create a copy of RelationshipRoleNames
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RelationshipRoleNamesCopyWith<_RelationshipRoleNames> get copyWith => __$RelationshipRoleNamesCopyWithImpl<_RelationshipRoleNames>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RelationshipRoleNamesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RelationshipRoleNames&&(identical(other.male, male) || other.male == male)&&(identical(other.female, female) || other.female == female)&&(identical(other.neutral, neutral) || other.neutral == neutral));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,male,female,neutral);

@override
String toString() {
  return 'RelationshipRoleNames(male: $male, female: $female, neutral: $neutral)';
}


}

/// @nodoc
abstract mixin class _$RelationshipRoleNamesCopyWith<$Res> implements $RelationshipRoleNamesCopyWith<$Res> {
  factory _$RelationshipRoleNamesCopyWith(_RelationshipRoleNames value, $Res Function(_RelationshipRoleNames) _then) = __$RelationshipRoleNamesCopyWithImpl;
@override @useResult
$Res call({
 String male, String female, String neutral
});




}
/// @nodoc
class __$RelationshipRoleNamesCopyWithImpl<$Res>
    implements _$RelationshipRoleNamesCopyWith<$Res> {
  __$RelationshipRoleNamesCopyWithImpl(this._self, this._then);

  final _RelationshipRoleNames _self;
  final $Res Function(_RelationshipRoleNames) _then;

/// Create a copy of RelationshipRoleNames
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? male = null,Object? female = null,Object? neutral = null,}) {
  return _then(_RelationshipRoleNames(
male: null == male ? _self.male : male // ignore: cast_nullable_to_non_nullable
as String,female: null == female ? _self.female : female // ignore: cast_nullable_to_non_nullable
as String,neutral: null == neutral ? _self.neutral : neutral // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
