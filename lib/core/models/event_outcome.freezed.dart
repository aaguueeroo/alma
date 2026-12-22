// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_outcome.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EventOutcome {

 double get weight; String? get resultDialogText; String? get logMessage; EventConsequences get consequences;
/// Create a copy of EventOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventOutcomeCopyWith<EventOutcome> get copyWith => _$EventOutcomeCopyWithImpl<EventOutcome>(this as EventOutcome, _$identity);

  /// Serializes this EventOutcome to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventOutcome&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.resultDialogText, resultDialogText) || other.resultDialogText == resultDialogText)&&(identical(other.logMessage, logMessage) || other.logMessage == logMessage)&&(identical(other.consequences, consequences) || other.consequences == consequences));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,weight,resultDialogText,logMessage,consequences);

@override
String toString() {
  return 'EventOutcome(weight: $weight, resultDialogText: $resultDialogText, logMessage: $logMessage, consequences: $consequences)';
}


}

/// @nodoc
abstract mixin class $EventOutcomeCopyWith<$Res>  {
  factory $EventOutcomeCopyWith(EventOutcome value, $Res Function(EventOutcome) _then) = _$EventOutcomeCopyWithImpl;
@useResult
$Res call({
 double weight, String? resultDialogText, String? logMessage, EventConsequences consequences
});


$EventConsequencesCopyWith<$Res> get consequences;

}
/// @nodoc
class _$EventOutcomeCopyWithImpl<$Res>
    implements $EventOutcomeCopyWith<$Res> {
  _$EventOutcomeCopyWithImpl(this._self, this._then);

  final EventOutcome _self;
  final $Res Function(EventOutcome) _then;

/// Create a copy of EventOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? weight = null,Object? resultDialogText = freezed,Object? logMessage = freezed,Object? consequences = null,}) {
  return _then(_self.copyWith(
weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double,resultDialogText: freezed == resultDialogText ? _self.resultDialogText : resultDialogText // ignore: cast_nullable_to_non_nullable
as String?,logMessage: freezed == logMessage ? _self.logMessage : logMessage // ignore: cast_nullable_to_non_nullable
as String?,consequences: null == consequences ? _self.consequences : consequences // ignore: cast_nullable_to_non_nullable
as EventConsequences,
  ));
}
/// Create a copy of EventOutcome
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventConsequencesCopyWith<$Res> get consequences {
  
  return $EventConsequencesCopyWith<$Res>(_self.consequences, (value) {
    return _then(_self.copyWith(consequences: value));
  });
}
}


/// Adds pattern-matching-related methods to [EventOutcome].
extension EventOutcomePatterns on EventOutcome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventOutcome value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventOutcome() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventOutcome value)  $default,){
final _that = this;
switch (_that) {
case _EventOutcome():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventOutcome value)?  $default,){
final _that = this;
switch (_that) {
case _EventOutcome() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double weight,  String? resultDialogText,  String? logMessage,  EventConsequences consequences)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventOutcome() when $default != null:
return $default(_that.weight,_that.resultDialogText,_that.logMessage,_that.consequences);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double weight,  String? resultDialogText,  String? logMessage,  EventConsequences consequences)  $default,) {final _that = this;
switch (_that) {
case _EventOutcome():
return $default(_that.weight,_that.resultDialogText,_that.logMessage,_that.consequences);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double weight,  String? resultDialogText,  String? logMessage,  EventConsequences consequences)?  $default,) {final _that = this;
switch (_that) {
case _EventOutcome() when $default != null:
return $default(_that.weight,_that.resultDialogText,_that.logMessage,_that.consequences);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventOutcome implements EventOutcome {
  const _EventOutcome({this.weight = 1.0, this.resultDialogText, this.logMessage, this.consequences = const EventConsequences()});
  factory _EventOutcome.fromJson(Map<String, dynamic> json) => _$EventOutcomeFromJson(json);

@override@JsonKey() final  double weight;
@override final  String? resultDialogText;
@override final  String? logMessage;
@override@JsonKey() final  EventConsequences consequences;

/// Create a copy of EventOutcome
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventOutcomeCopyWith<_EventOutcome> get copyWith => __$EventOutcomeCopyWithImpl<_EventOutcome>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventOutcomeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventOutcome&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.resultDialogText, resultDialogText) || other.resultDialogText == resultDialogText)&&(identical(other.logMessage, logMessage) || other.logMessage == logMessage)&&(identical(other.consequences, consequences) || other.consequences == consequences));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,weight,resultDialogText,logMessage,consequences);

@override
String toString() {
  return 'EventOutcome(weight: $weight, resultDialogText: $resultDialogText, logMessage: $logMessage, consequences: $consequences)';
}


}

/// @nodoc
abstract mixin class _$EventOutcomeCopyWith<$Res> implements $EventOutcomeCopyWith<$Res> {
  factory _$EventOutcomeCopyWith(_EventOutcome value, $Res Function(_EventOutcome) _then) = __$EventOutcomeCopyWithImpl;
@override @useResult
$Res call({
 double weight, String? resultDialogText, String? logMessage, EventConsequences consequences
});


@override $EventConsequencesCopyWith<$Res> get consequences;

}
/// @nodoc
class __$EventOutcomeCopyWithImpl<$Res>
    implements _$EventOutcomeCopyWith<$Res> {
  __$EventOutcomeCopyWithImpl(this._self, this._then);

  final _EventOutcome _self;
  final $Res Function(_EventOutcome) _then;

/// Create a copy of EventOutcome
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? weight = null,Object? resultDialogText = freezed,Object? logMessage = freezed,Object? consequences = null,}) {
  return _then(_EventOutcome(
weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double,resultDialogText: freezed == resultDialogText ? _self.resultDialogText : resultDialogText // ignore: cast_nullable_to_non_nullable
as String?,logMessage: freezed == logMessage ? _self.logMessage : logMessage // ignore: cast_nullable_to_non_nullable
as String?,consequences: null == consequences ? _self.consequences : consequences // ignore: cast_nullable_to_non_nullable
as EventConsequences,
  ));
}

/// Create a copy of EventOutcome
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventConsequencesCopyWith<$Res> get consequences {
  
  return $EventConsequencesCopyWith<$Res>(_self.consequences, (value) {
    return _then(_self.copyWith(consequences: value));
  });
}
}

// dart format on
