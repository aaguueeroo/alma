// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'store_effect.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StoreEffect {

 StoreEffectType get type; double get value;/// Last age at which the effect counts. Null when it always does.
 int? get untilAge;/// Effects of the same type and group do not add up: only the strongest counts.
 String? get exclusiveGroup;
/// Create a copy of StoreEffect
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreEffectCopyWith<StoreEffect> get copyWith => _$StoreEffectCopyWithImpl<StoreEffect>(this as StoreEffect, _$identity);

  /// Serializes this StoreEffect to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreEffect&&(identical(other.type, type) || other.type == type)&&(identical(other.value, value) || other.value == value)&&(identical(other.untilAge, untilAge) || other.untilAge == untilAge)&&(identical(other.exclusiveGroup, exclusiveGroup) || other.exclusiveGroup == exclusiveGroup));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,value,untilAge,exclusiveGroup);

@override
String toString() {
  return 'StoreEffect(type: $type, value: $value, untilAge: $untilAge, exclusiveGroup: $exclusiveGroup)';
}


}

/// @nodoc
abstract mixin class $StoreEffectCopyWith<$Res>  {
  factory $StoreEffectCopyWith(StoreEffect value, $Res Function(StoreEffect) _then) = _$StoreEffectCopyWithImpl;
@useResult
$Res call({
 StoreEffectType type, double value, int? untilAge, String? exclusiveGroup
});




}
/// @nodoc
class _$StoreEffectCopyWithImpl<$Res>
    implements $StoreEffectCopyWith<$Res> {
  _$StoreEffectCopyWithImpl(this._self, this._then);

  final StoreEffect _self;
  final $Res Function(StoreEffect) _then;

/// Create a copy of StoreEffect
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? value = null,Object? untilAge = freezed,Object? exclusiveGroup = freezed,}) {
  return _then(_self.copyWith(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as StoreEffectType,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double,untilAge: freezed == untilAge ? _self.untilAge : untilAge // ignore: cast_nullable_to_non_nullable
as int?,exclusiveGroup: freezed == exclusiveGroup ? _self.exclusiveGroup : exclusiveGroup // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StoreEffect].
extension StoreEffectPatterns on StoreEffect {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoreEffect value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoreEffect() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoreEffect value)  $default,){
final _that = this;
switch (_that) {
case _StoreEffect():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoreEffect value)?  $default,){
final _that = this;
switch (_that) {
case _StoreEffect() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( StoreEffectType type,  double value,  int? untilAge,  String? exclusiveGroup)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoreEffect() when $default != null:
return $default(_that.type,_that.value,_that.untilAge,_that.exclusiveGroup);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( StoreEffectType type,  double value,  int? untilAge,  String? exclusiveGroup)  $default,) {final _that = this;
switch (_that) {
case _StoreEffect():
return $default(_that.type,_that.value,_that.untilAge,_that.exclusiveGroup);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( StoreEffectType type,  double value,  int? untilAge,  String? exclusiveGroup)?  $default,) {final _that = this;
switch (_that) {
case _StoreEffect() when $default != null:
return $default(_that.type,_that.value,_that.untilAge,_that.exclusiveGroup);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StoreEffect extends StoreEffect {
  const _StoreEffect({required this.type, required this.value, this.untilAge, this.exclusiveGroup}): super._();
  factory _StoreEffect.fromJson(Map<String, dynamic> json) => _$StoreEffectFromJson(json);

@override final  StoreEffectType type;
@override final  double value;
/// Last age at which the effect counts. Null when it always does.
@override final  int? untilAge;
/// Effects of the same type and group do not add up: only the strongest counts.
@override final  String? exclusiveGroup;

/// Create a copy of StoreEffect
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoreEffectCopyWith<_StoreEffect> get copyWith => __$StoreEffectCopyWithImpl<_StoreEffect>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StoreEffectToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoreEffect&&(identical(other.type, type) || other.type == type)&&(identical(other.value, value) || other.value == value)&&(identical(other.untilAge, untilAge) || other.untilAge == untilAge)&&(identical(other.exclusiveGroup, exclusiveGroup) || other.exclusiveGroup == exclusiveGroup));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,value,untilAge,exclusiveGroup);

@override
String toString() {
  return 'StoreEffect(type: $type, value: $value, untilAge: $untilAge, exclusiveGroup: $exclusiveGroup)';
}


}

/// @nodoc
abstract mixin class _$StoreEffectCopyWith<$Res> implements $StoreEffectCopyWith<$Res> {
  factory _$StoreEffectCopyWith(_StoreEffect value, $Res Function(_StoreEffect) _then) = __$StoreEffectCopyWithImpl;
@override @useResult
$Res call({
 StoreEffectType type, double value, int? untilAge, String? exclusiveGroup
});




}
/// @nodoc
class __$StoreEffectCopyWithImpl<$Res>
    implements _$StoreEffectCopyWith<$Res> {
  __$StoreEffectCopyWithImpl(this._self, this._then);

  final _StoreEffect _self;
  final $Res Function(_StoreEffect) _then;

/// Create a copy of StoreEffect
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? value = null,Object? untilAge = freezed,Object? exclusiveGroup = freezed,}) {
  return _then(_StoreEffect(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as StoreEffectType,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double,untilAge: freezed == untilAge ? _self.untilAge : untilAge // ignore: cast_nullable_to_non_nullable
as int?,exclusiveGroup: freezed == exclusiveGroup ? _self.exclusiveGroup : exclusiveGroup // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
