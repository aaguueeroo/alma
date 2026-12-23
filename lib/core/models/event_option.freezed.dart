// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_option.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EventOption {

 String get description; List<EventOutcome> get outcomes;
/// Create a copy of EventOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventOptionCopyWith<EventOption> get copyWith => _$EventOptionCopyWithImpl<EventOption>(this as EventOption, _$identity);

  /// Serializes this EventOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventOption&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.outcomes, outcomes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,description,const DeepCollectionEquality().hash(outcomes));

@override
String toString() {
  return 'EventOption(description: $description, outcomes: $outcomes)';
}


}

/// @nodoc
abstract mixin class $EventOptionCopyWith<$Res>  {
  factory $EventOptionCopyWith(EventOption value, $Res Function(EventOption) _then) = _$EventOptionCopyWithImpl;
@useResult
$Res call({
 String description, List<EventOutcome> outcomes
});




}
/// @nodoc
class _$EventOptionCopyWithImpl<$Res>
    implements $EventOptionCopyWith<$Res> {
  _$EventOptionCopyWithImpl(this._self, this._then);

  final EventOption _self;
  final $Res Function(EventOption) _then;

/// Create a copy of EventOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? description = null,Object? outcomes = null,}) {
  return _then(_self.copyWith(
description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,outcomes: null == outcomes ? _self.outcomes : outcomes // ignore: cast_nullable_to_non_nullable
as List<EventOutcome>,
  ));
}

}


/// Adds pattern-matching-related methods to [EventOption].
extension EventOptionPatterns on EventOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventOption value)  $default,){
final _that = this;
switch (_that) {
case _EventOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventOption value)?  $default,){
final _that = this;
switch (_that) {
case _EventOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String description,  List<EventOutcome> outcomes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventOption() when $default != null:
return $default(_that.description,_that.outcomes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String description,  List<EventOutcome> outcomes)  $default,) {final _that = this;
switch (_that) {
case _EventOption():
return $default(_that.description,_that.outcomes);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String description,  List<EventOutcome> outcomes)?  $default,) {final _that = this;
switch (_that) {
case _EventOption() when $default != null:
return $default(_that.description,_that.outcomes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventOption implements EventOption {
  const _EventOption({required this.description, required final  List<EventOutcome> outcomes}): _outcomes = outcomes;
  factory _EventOption.fromJson(Map<String, dynamic> json) => _$EventOptionFromJson(json);

@override final  String description;
 final  List<EventOutcome> _outcomes;
@override List<EventOutcome> get outcomes {
  if (_outcomes is EqualUnmodifiableListView) return _outcomes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_outcomes);
}


/// Create a copy of EventOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventOptionCopyWith<_EventOption> get copyWith => __$EventOptionCopyWithImpl<_EventOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventOptionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventOption&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other._outcomes, _outcomes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,description,const DeepCollectionEquality().hash(_outcomes));

@override
String toString() {
  return 'EventOption(description: $description, outcomes: $outcomes)';
}


}

/// @nodoc
abstract mixin class _$EventOptionCopyWith<$Res> implements $EventOptionCopyWith<$Res> {
  factory _$EventOptionCopyWith(_EventOption value, $Res Function(_EventOption) _then) = __$EventOptionCopyWithImpl;
@override @useResult
$Res call({
 String description, List<EventOutcome> outcomes
});




}
/// @nodoc
class __$EventOptionCopyWithImpl<$Res>
    implements _$EventOptionCopyWith<$Res> {
  __$EventOptionCopyWithImpl(this._self, this._then);

  final _EventOption _self;
  final $Res Function(_EventOption) _then;

/// Create a copy of EventOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? description = null,Object? outcomes = null,}) {
  return _then(_EventOption(
description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,outcomes: null == outcomes ? _self._outcomes : outcomes // ignore: cast_nullable_to_non_nullable
as List<EventOutcome>,
  ));
}


}

// dart format on
