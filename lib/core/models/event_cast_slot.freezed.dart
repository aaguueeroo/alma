// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_cast_slot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EventCastSlot {

/// Any of these relationship types. Leave it empty only in a follow-up
/// whose slot always comes from the event that unlocked it.
 List<String> get relationshipTypeIds; int? get minValue; int? get maxValue;/// The person's own age. Someone whose age is unknown fits no age limit.
 int? get minAge; int? get maxAge;/// Whether the person lives with the player. Null when it doesn't matter.
 bool? get cohabiting;/// When nobody fits, the event brings someone new of the first type.
 bool get createIfMissing;
/// Create a copy of EventCastSlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventCastSlotCopyWith<EventCastSlot> get copyWith => _$EventCastSlotCopyWithImpl<EventCastSlot>(this as EventCastSlot, _$identity);

  /// Serializes this EventCastSlot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventCastSlot&&const DeepCollectionEquality().equals(other.relationshipTypeIds, relationshipTypeIds)&&(identical(other.minValue, minValue) || other.minValue == minValue)&&(identical(other.maxValue, maxValue) || other.maxValue == maxValue)&&(identical(other.minAge, minAge) || other.minAge == minAge)&&(identical(other.maxAge, maxAge) || other.maxAge == maxAge)&&(identical(other.cohabiting, cohabiting) || other.cohabiting == cohabiting)&&(identical(other.createIfMissing, createIfMissing) || other.createIfMissing == createIfMissing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(relationshipTypeIds),minValue,maxValue,minAge,maxAge,cohabiting,createIfMissing);

@override
String toString() {
  return 'EventCastSlot(relationshipTypeIds: $relationshipTypeIds, minValue: $minValue, maxValue: $maxValue, minAge: $minAge, maxAge: $maxAge, cohabiting: $cohabiting, createIfMissing: $createIfMissing)';
}


}

/// @nodoc
abstract mixin class $EventCastSlotCopyWith<$Res>  {
  factory $EventCastSlotCopyWith(EventCastSlot value, $Res Function(EventCastSlot) _then) = _$EventCastSlotCopyWithImpl;
@useResult
$Res call({
 List<String> relationshipTypeIds, int? minValue, int? maxValue, int? minAge, int? maxAge, bool? cohabiting, bool createIfMissing
});




}
/// @nodoc
class _$EventCastSlotCopyWithImpl<$Res>
    implements $EventCastSlotCopyWith<$Res> {
  _$EventCastSlotCopyWithImpl(this._self, this._then);

  final EventCastSlot _self;
  final $Res Function(EventCastSlot) _then;

/// Create a copy of EventCastSlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? relationshipTypeIds = null,Object? minValue = freezed,Object? maxValue = freezed,Object? minAge = freezed,Object? maxAge = freezed,Object? cohabiting = freezed,Object? createIfMissing = null,}) {
  return _then(_self.copyWith(
relationshipTypeIds: null == relationshipTypeIds ? _self.relationshipTypeIds : relationshipTypeIds // ignore: cast_nullable_to_non_nullable
as List<String>,minValue: freezed == minValue ? _self.minValue : minValue // ignore: cast_nullable_to_non_nullable
as int?,maxValue: freezed == maxValue ? _self.maxValue : maxValue // ignore: cast_nullable_to_non_nullable
as int?,minAge: freezed == minAge ? _self.minAge : minAge // ignore: cast_nullable_to_non_nullable
as int?,maxAge: freezed == maxAge ? _self.maxAge : maxAge // ignore: cast_nullable_to_non_nullable
as int?,cohabiting: freezed == cohabiting ? _self.cohabiting : cohabiting // ignore: cast_nullable_to_non_nullable
as bool?,createIfMissing: null == createIfMissing ? _self.createIfMissing : createIfMissing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [EventCastSlot].
extension EventCastSlotPatterns on EventCastSlot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventCastSlot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventCastSlot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventCastSlot value)  $default,){
final _that = this;
switch (_that) {
case _EventCastSlot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventCastSlot value)?  $default,){
final _that = this;
switch (_that) {
case _EventCastSlot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> relationshipTypeIds,  int? minValue,  int? maxValue,  int? minAge,  int? maxAge,  bool? cohabiting,  bool createIfMissing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventCastSlot() when $default != null:
return $default(_that.relationshipTypeIds,_that.minValue,_that.maxValue,_that.minAge,_that.maxAge,_that.cohabiting,_that.createIfMissing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> relationshipTypeIds,  int? minValue,  int? maxValue,  int? minAge,  int? maxAge,  bool? cohabiting,  bool createIfMissing)  $default,) {final _that = this;
switch (_that) {
case _EventCastSlot():
return $default(_that.relationshipTypeIds,_that.minValue,_that.maxValue,_that.minAge,_that.maxAge,_that.cohabiting,_that.createIfMissing);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> relationshipTypeIds,  int? minValue,  int? maxValue,  int? minAge,  int? maxAge,  bool? cohabiting,  bool createIfMissing)?  $default,) {final _that = this;
switch (_that) {
case _EventCastSlot() when $default != null:
return $default(_that.relationshipTypeIds,_that.minValue,_that.maxValue,_that.minAge,_that.maxAge,_that.cohabiting,_that.createIfMissing);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventCastSlot extends EventCastSlot {
  const _EventCastSlot({final  List<String> relationshipTypeIds = const [], this.minValue, this.maxValue, this.minAge, this.maxAge, this.cohabiting, this.createIfMissing = false}): _relationshipTypeIds = relationshipTypeIds,super._();
  factory _EventCastSlot.fromJson(Map<String, dynamic> json) => _$EventCastSlotFromJson(json);

/// Any of these relationship types. Leave it empty only in a follow-up
/// whose slot always comes from the event that unlocked it.
 final  List<String> _relationshipTypeIds;
/// Any of these relationship types. Leave it empty only in a follow-up
/// whose slot always comes from the event that unlocked it.
@override@JsonKey() List<String> get relationshipTypeIds {
  if (_relationshipTypeIds is EqualUnmodifiableListView) return _relationshipTypeIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_relationshipTypeIds);
}

@override final  int? minValue;
@override final  int? maxValue;
/// The person's own age. Someone whose age is unknown fits no age limit.
@override final  int? minAge;
@override final  int? maxAge;
/// Whether the person lives with the player. Null when it doesn't matter.
@override final  bool? cohabiting;
/// When nobody fits, the event brings someone new of the first type.
@override@JsonKey() final  bool createIfMissing;

/// Create a copy of EventCastSlot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventCastSlotCopyWith<_EventCastSlot> get copyWith => __$EventCastSlotCopyWithImpl<_EventCastSlot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventCastSlotToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventCastSlot&&const DeepCollectionEquality().equals(other._relationshipTypeIds, _relationshipTypeIds)&&(identical(other.minValue, minValue) || other.minValue == minValue)&&(identical(other.maxValue, maxValue) || other.maxValue == maxValue)&&(identical(other.minAge, minAge) || other.minAge == minAge)&&(identical(other.maxAge, maxAge) || other.maxAge == maxAge)&&(identical(other.cohabiting, cohabiting) || other.cohabiting == cohabiting)&&(identical(other.createIfMissing, createIfMissing) || other.createIfMissing == createIfMissing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_relationshipTypeIds),minValue,maxValue,minAge,maxAge,cohabiting,createIfMissing);

@override
String toString() {
  return 'EventCastSlot(relationshipTypeIds: $relationshipTypeIds, minValue: $minValue, maxValue: $maxValue, minAge: $minAge, maxAge: $maxAge, cohabiting: $cohabiting, createIfMissing: $createIfMissing)';
}


}

/// @nodoc
abstract mixin class _$EventCastSlotCopyWith<$Res> implements $EventCastSlotCopyWith<$Res> {
  factory _$EventCastSlotCopyWith(_EventCastSlot value, $Res Function(_EventCastSlot) _then) = __$EventCastSlotCopyWithImpl;
@override @useResult
$Res call({
 List<String> relationshipTypeIds, int? minValue, int? maxValue, int? minAge, int? maxAge, bool? cohabiting, bool createIfMissing
});




}
/// @nodoc
class __$EventCastSlotCopyWithImpl<$Res>
    implements _$EventCastSlotCopyWith<$Res> {
  __$EventCastSlotCopyWithImpl(this._self, this._then);

  final _EventCastSlot _self;
  final $Res Function(_EventCastSlot) _then;

/// Create a copy of EventCastSlot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? relationshipTypeIds = null,Object? minValue = freezed,Object? maxValue = freezed,Object? minAge = freezed,Object? maxAge = freezed,Object? cohabiting = freezed,Object? createIfMissing = null,}) {
  return _then(_EventCastSlot(
relationshipTypeIds: null == relationshipTypeIds ? _self._relationshipTypeIds : relationshipTypeIds // ignore: cast_nullable_to_non_nullable
as List<String>,minValue: freezed == minValue ? _self.minValue : minValue // ignore: cast_nullable_to_non_nullable
as int?,maxValue: freezed == maxValue ? _self.maxValue : maxValue // ignore: cast_nullable_to_non_nullable
as int?,minAge: freezed == minAge ? _self.minAge : minAge // ignore: cast_nullable_to_non_nullable
as int?,maxAge: freezed == maxAge ? _self.maxAge : maxAge // ignore: cast_nullable_to_non_nullable
as int?,cohabiting: freezed == cohabiting ? _self.cohabiting : cohabiting // ignore: cast_nullable_to_non_nullable
as bool?,createIfMissing: null == createIfMissing ? _self.createIfMissing : createIfMissing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
