// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'relationship_event_appearance.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RelationshipEventAppearance {

/// Counts everyone of this type the life ever had, dead or gone included.
 int? get maxInLife; EventAppearanceRequirement? get requires;
/// Create a copy of RelationshipEventAppearance
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RelationshipEventAppearanceCopyWith<RelationshipEventAppearance> get copyWith => _$RelationshipEventAppearanceCopyWithImpl<RelationshipEventAppearance>(this as RelationshipEventAppearance, _$identity);

  /// Serializes this RelationshipEventAppearance to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RelationshipEventAppearance&&(identical(other.maxInLife, maxInLife) || other.maxInLife == maxInLife)&&(identical(other.requires, requires) || other.requires == requires));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,maxInLife,requires);

@override
String toString() {
  return 'RelationshipEventAppearance(maxInLife: $maxInLife, requires: $requires)';
}


}

/// @nodoc
abstract mixin class $RelationshipEventAppearanceCopyWith<$Res>  {
  factory $RelationshipEventAppearanceCopyWith(RelationshipEventAppearance value, $Res Function(RelationshipEventAppearance) _then) = _$RelationshipEventAppearanceCopyWithImpl;
@useResult
$Res call({
 int? maxInLife, EventAppearanceRequirement? requires
});




}
/// @nodoc
class _$RelationshipEventAppearanceCopyWithImpl<$Res>
    implements $RelationshipEventAppearanceCopyWith<$Res> {
  _$RelationshipEventAppearanceCopyWithImpl(this._self, this._then);

  final RelationshipEventAppearance _self;
  final $Res Function(RelationshipEventAppearance) _then;

/// Create a copy of RelationshipEventAppearance
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? maxInLife = freezed,Object? requires = freezed,}) {
  return _then(_self.copyWith(
maxInLife: freezed == maxInLife ? _self.maxInLife : maxInLife // ignore: cast_nullable_to_non_nullable
as int?,requires: freezed == requires ? _self.requires : requires // ignore: cast_nullable_to_non_nullable
as EventAppearanceRequirement?,
  ));
}

}


/// Adds pattern-matching-related methods to [RelationshipEventAppearance].
extension RelationshipEventAppearancePatterns on RelationshipEventAppearance {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RelationshipEventAppearance value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RelationshipEventAppearance() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RelationshipEventAppearance value)  $default,){
final _that = this;
switch (_that) {
case _RelationshipEventAppearance():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RelationshipEventAppearance value)?  $default,){
final _that = this;
switch (_that) {
case _RelationshipEventAppearance() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? maxInLife,  EventAppearanceRequirement? requires)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RelationshipEventAppearance() when $default != null:
return $default(_that.maxInLife,_that.requires);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? maxInLife,  EventAppearanceRequirement? requires)  $default,) {final _that = this;
switch (_that) {
case _RelationshipEventAppearance():
return $default(_that.maxInLife,_that.requires);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? maxInLife,  EventAppearanceRequirement? requires)?  $default,) {final _that = this;
switch (_that) {
case _RelationshipEventAppearance() when $default != null:
return $default(_that.maxInLife,_that.requires);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RelationshipEventAppearance implements RelationshipEventAppearance {
  const _RelationshipEventAppearance({this.maxInLife, this.requires});
  factory _RelationshipEventAppearance.fromJson(Map<String, dynamic> json) => _$RelationshipEventAppearanceFromJson(json);

/// Counts everyone of this type the life ever had, dead or gone included.
@override final  int? maxInLife;
@override final  EventAppearanceRequirement? requires;

/// Create a copy of RelationshipEventAppearance
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RelationshipEventAppearanceCopyWith<_RelationshipEventAppearance> get copyWith => __$RelationshipEventAppearanceCopyWithImpl<_RelationshipEventAppearance>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RelationshipEventAppearanceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RelationshipEventAppearance&&(identical(other.maxInLife, maxInLife) || other.maxInLife == maxInLife)&&(identical(other.requires, requires) || other.requires == requires));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,maxInLife,requires);

@override
String toString() {
  return 'RelationshipEventAppearance(maxInLife: $maxInLife, requires: $requires)';
}


}

/// @nodoc
abstract mixin class _$RelationshipEventAppearanceCopyWith<$Res> implements $RelationshipEventAppearanceCopyWith<$Res> {
  factory _$RelationshipEventAppearanceCopyWith(_RelationshipEventAppearance value, $Res Function(_RelationshipEventAppearance) _then) = __$RelationshipEventAppearanceCopyWithImpl;
@override @useResult
$Res call({
 int? maxInLife, EventAppearanceRequirement? requires
});




}
/// @nodoc
class __$RelationshipEventAppearanceCopyWithImpl<$Res>
    implements _$RelationshipEventAppearanceCopyWith<$Res> {
  __$RelationshipEventAppearanceCopyWithImpl(this._self, this._then);

  final _RelationshipEventAppearance _self;
  final $Res Function(_RelationshipEventAppearance) _then;

/// Create a copy of RelationshipEventAppearance
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? maxInLife = freezed,Object? requires = freezed,}) {
  return _then(_RelationshipEventAppearance(
maxInLife: freezed == maxInLife ? _self.maxInLife : maxInLife // ignore: cast_nullable_to_non_nullable
as int?,requires: freezed == requires ? _self.requires : requires // ignore: cast_nullable_to_non_nullable
as EventAppearanceRequirement?,
  ));
}


}

// dart format on
