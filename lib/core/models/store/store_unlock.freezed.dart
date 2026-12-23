// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'store_unlock.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StoreUnlock {

 LifeStage get lifeStage;
/// Create a copy of StoreUnlock
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreUnlockCopyWith<StoreUnlock> get copyWith => _$StoreUnlockCopyWithImpl<StoreUnlock>(this as StoreUnlock, _$identity);

  /// Serializes this StoreUnlock to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreUnlock&&(identical(other.lifeStage, lifeStage) || other.lifeStage == lifeStage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,lifeStage);

@override
String toString() {
  return 'StoreUnlock(lifeStage: $lifeStage)';
}


}

/// @nodoc
abstract mixin class $StoreUnlockCopyWith<$Res>  {
  factory $StoreUnlockCopyWith(StoreUnlock value, $Res Function(StoreUnlock) _then) = _$StoreUnlockCopyWithImpl;
@useResult
$Res call({
 LifeStage lifeStage
});




}
/// @nodoc
class _$StoreUnlockCopyWithImpl<$Res>
    implements $StoreUnlockCopyWith<$Res> {
  _$StoreUnlockCopyWithImpl(this._self, this._then);

  final StoreUnlock _self;
  final $Res Function(StoreUnlock) _then;

/// Create a copy of StoreUnlock
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lifeStage = null,}) {
  return _then(_self.copyWith(
lifeStage: null == lifeStage ? _self.lifeStage : lifeStage // ignore: cast_nullable_to_non_nullable
as LifeStage,
  ));
}

}


/// Adds pattern-matching-related methods to [StoreUnlock].
extension StoreUnlockPatterns on StoreUnlock {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoreUnlock value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoreUnlock() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoreUnlock value)  $default,){
final _that = this;
switch (_that) {
case _StoreUnlock():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoreUnlock value)?  $default,){
final _that = this;
switch (_that) {
case _StoreUnlock() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LifeStage lifeStage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoreUnlock() when $default != null:
return $default(_that.lifeStage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LifeStage lifeStage)  $default,) {final _that = this;
switch (_that) {
case _StoreUnlock():
return $default(_that.lifeStage);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LifeStage lifeStage)?  $default,) {final _that = this;
switch (_that) {
case _StoreUnlock() when $default != null:
return $default(_that.lifeStage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StoreUnlock implements StoreUnlock {
  const _StoreUnlock({this.lifeStage = LifeStage.child});
  factory _StoreUnlock.fromJson(Map<String, dynamic> json) => _$StoreUnlockFromJson(json);

@override@JsonKey() final  LifeStage lifeStage;

/// Create a copy of StoreUnlock
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoreUnlockCopyWith<_StoreUnlock> get copyWith => __$StoreUnlockCopyWithImpl<_StoreUnlock>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StoreUnlockToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoreUnlock&&(identical(other.lifeStage, lifeStage) || other.lifeStage == lifeStage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,lifeStage);

@override
String toString() {
  return 'StoreUnlock(lifeStage: $lifeStage)';
}


}

/// @nodoc
abstract mixin class _$StoreUnlockCopyWith<$Res> implements $StoreUnlockCopyWith<$Res> {
  factory _$StoreUnlockCopyWith(_StoreUnlock value, $Res Function(_StoreUnlock) _then) = __$StoreUnlockCopyWithImpl;
@override @useResult
$Res call({
 LifeStage lifeStage
});




}
/// @nodoc
class __$StoreUnlockCopyWithImpl<$Res>
    implements _$StoreUnlockCopyWith<$Res> {
  __$StoreUnlockCopyWithImpl(this._self, this._then);

  final _StoreUnlock _self;
  final $Res Function(_StoreUnlock) _then;

/// Create a copy of StoreUnlock
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lifeStage = null,}) {
  return _then(_StoreUnlock(
lifeStage: null == lifeStage ? _self.lifeStage : lifeStage // ignore: cast_nullable_to_non_nullable
as LifeStage,
  ));
}


}

// dart format on
