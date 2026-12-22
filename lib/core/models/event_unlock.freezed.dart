// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_unlock.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EventUnlock {

 int get year;/// Cast slot name to NPC id.
 Map<String, String> get castNpcIds;/// Whether a follow-up has already come.
 bool get hasHappened;
/// Create a copy of EventUnlock
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventUnlockCopyWith<EventUnlock> get copyWith => _$EventUnlockCopyWithImpl<EventUnlock>(this as EventUnlock, _$identity);

  /// Serializes this EventUnlock to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventUnlock&&(identical(other.year, year) || other.year == year)&&const DeepCollectionEquality().equals(other.castNpcIds, castNpcIds)&&(identical(other.hasHappened, hasHappened) || other.hasHappened == hasHappened));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,year,const DeepCollectionEquality().hash(castNpcIds),hasHappened);

@override
String toString() {
  return 'EventUnlock(year: $year, castNpcIds: $castNpcIds, hasHappened: $hasHappened)';
}


}

/// @nodoc
abstract mixin class $EventUnlockCopyWith<$Res>  {
  factory $EventUnlockCopyWith(EventUnlock value, $Res Function(EventUnlock) _then) = _$EventUnlockCopyWithImpl;
@useResult
$Res call({
 int year, Map<String, String> castNpcIds, bool hasHappened
});




}
/// @nodoc
class _$EventUnlockCopyWithImpl<$Res>
    implements $EventUnlockCopyWith<$Res> {
  _$EventUnlockCopyWithImpl(this._self, this._then);

  final EventUnlock _self;
  final $Res Function(EventUnlock) _then;

/// Create a copy of EventUnlock
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? year = null,Object? castNpcIds = null,Object? hasHappened = null,}) {
  return _then(_self.copyWith(
year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,castNpcIds: null == castNpcIds ? _self.castNpcIds : castNpcIds // ignore: cast_nullable_to_non_nullable
as Map<String, String>,hasHappened: null == hasHappened ? _self.hasHappened : hasHappened // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [EventUnlock].
extension EventUnlockPatterns on EventUnlock {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventUnlock value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventUnlock() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventUnlock value)  $default,){
final _that = this;
switch (_that) {
case _EventUnlock():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventUnlock value)?  $default,){
final _that = this;
switch (_that) {
case _EventUnlock() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int year,  Map<String, String> castNpcIds,  bool hasHappened)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventUnlock() when $default != null:
return $default(_that.year,_that.castNpcIds,_that.hasHappened);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int year,  Map<String, String> castNpcIds,  bool hasHappened)  $default,) {final _that = this;
switch (_that) {
case _EventUnlock():
return $default(_that.year,_that.castNpcIds,_that.hasHappened);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int year,  Map<String, String> castNpcIds,  bool hasHappened)?  $default,) {final _that = this;
switch (_that) {
case _EventUnlock() when $default != null:
return $default(_that.year,_that.castNpcIds,_that.hasHappened);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventUnlock implements EventUnlock {
  const _EventUnlock({required this.year, final  Map<String, String> castNpcIds = const {}, this.hasHappened = false}): _castNpcIds = castNpcIds;
  factory _EventUnlock.fromJson(Map<String, dynamic> json) => _$EventUnlockFromJson(json);

@override final  int year;
/// Cast slot name to NPC id.
 final  Map<String, String> _castNpcIds;
/// Cast slot name to NPC id.
@override@JsonKey() Map<String, String> get castNpcIds {
  if (_castNpcIds is EqualUnmodifiableMapView) return _castNpcIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_castNpcIds);
}

/// Whether a follow-up has already come.
@override@JsonKey() final  bool hasHappened;

/// Create a copy of EventUnlock
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventUnlockCopyWith<_EventUnlock> get copyWith => __$EventUnlockCopyWithImpl<_EventUnlock>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventUnlockToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventUnlock&&(identical(other.year, year) || other.year == year)&&const DeepCollectionEquality().equals(other._castNpcIds, _castNpcIds)&&(identical(other.hasHappened, hasHappened) || other.hasHappened == hasHappened));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,year,const DeepCollectionEquality().hash(_castNpcIds),hasHappened);

@override
String toString() {
  return 'EventUnlock(year: $year, castNpcIds: $castNpcIds, hasHappened: $hasHappened)';
}


}

/// @nodoc
abstract mixin class _$EventUnlockCopyWith<$Res> implements $EventUnlockCopyWith<$Res> {
  factory _$EventUnlockCopyWith(_EventUnlock value, $Res Function(_EventUnlock) _then) = __$EventUnlockCopyWithImpl;
@override @useResult
$Res call({
 int year, Map<String, String> castNpcIds, bool hasHappened
});




}
/// @nodoc
class __$EventUnlockCopyWithImpl<$Res>
    implements _$EventUnlockCopyWith<$Res> {
  __$EventUnlockCopyWithImpl(this._self, this._then);

  final _EventUnlock _self;
  final $Res Function(_EventUnlock) _then;

/// Create a copy of EventUnlock
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? year = null,Object? castNpcIds = null,Object? hasHappened = null,}) {
  return _then(_EventUnlock(
year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,castNpcIds: null == castNpcIds ? _self._castNpcIds : castNpcIds // ignore: cast_nullable_to_non_nullable
as Map<String, String>,hasHappened: null == hasHappened ? _self.hasHappened : hasHappened // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
