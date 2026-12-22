// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'store_home_kind.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StoreHomeKind {

 String get id; String get nameWithArticle;
/// Create a copy of StoreHomeKind
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreHomeKindCopyWith<StoreHomeKind> get copyWith => _$StoreHomeKindCopyWithImpl<StoreHomeKind>(this as StoreHomeKind, _$identity);

  /// Serializes this StoreHomeKind to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreHomeKind&&(identical(other.id, id) || other.id == id)&&(identical(other.nameWithArticle, nameWithArticle) || other.nameWithArticle == nameWithArticle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nameWithArticle);

@override
String toString() {
  return 'StoreHomeKind(id: $id, nameWithArticle: $nameWithArticle)';
}


}

/// @nodoc
abstract mixin class $StoreHomeKindCopyWith<$Res>  {
  factory $StoreHomeKindCopyWith(StoreHomeKind value, $Res Function(StoreHomeKind) _then) = _$StoreHomeKindCopyWithImpl;
@useResult
$Res call({
 String id, String nameWithArticle
});




}
/// @nodoc
class _$StoreHomeKindCopyWithImpl<$Res>
    implements $StoreHomeKindCopyWith<$Res> {
  _$StoreHomeKindCopyWithImpl(this._self, this._then);

  final StoreHomeKind _self;
  final $Res Function(StoreHomeKind) _then;

/// Create a copy of StoreHomeKind
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nameWithArticle = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameWithArticle: null == nameWithArticle ? _self.nameWithArticle : nameWithArticle // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [StoreHomeKind].
extension StoreHomeKindPatterns on StoreHomeKind {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoreHomeKind value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoreHomeKind() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoreHomeKind value)  $default,){
final _that = this;
switch (_that) {
case _StoreHomeKind():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoreHomeKind value)?  $default,){
final _that = this;
switch (_that) {
case _StoreHomeKind() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nameWithArticle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoreHomeKind() when $default != null:
return $default(_that.id,_that.nameWithArticle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nameWithArticle)  $default,) {final _that = this;
switch (_that) {
case _StoreHomeKind():
return $default(_that.id,_that.nameWithArticle);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nameWithArticle)?  $default,) {final _that = this;
switch (_that) {
case _StoreHomeKind() when $default != null:
return $default(_that.id,_that.nameWithArticle);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StoreHomeKind implements StoreHomeKind {
  const _StoreHomeKind({required this.id, required this.nameWithArticle});
  factory _StoreHomeKind.fromJson(Map<String, dynamic> json) => _$StoreHomeKindFromJson(json);

@override final  String id;
@override final  String nameWithArticle;

/// Create a copy of StoreHomeKind
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoreHomeKindCopyWith<_StoreHomeKind> get copyWith => __$StoreHomeKindCopyWithImpl<_StoreHomeKind>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StoreHomeKindToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoreHomeKind&&(identical(other.id, id) || other.id == id)&&(identical(other.nameWithArticle, nameWithArticle) || other.nameWithArticle == nameWithArticle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nameWithArticle);

@override
String toString() {
  return 'StoreHomeKind(id: $id, nameWithArticle: $nameWithArticle)';
}


}

/// @nodoc
abstract mixin class _$StoreHomeKindCopyWith<$Res> implements $StoreHomeKindCopyWith<$Res> {
  factory _$StoreHomeKindCopyWith(_StoreHomeKind value, $Res Function(_StoreHomeKind) _then) = __$StoreHomeKindCopyWithImpl;
@override @useResult
$Res call({
 String id, String nameWithArticle
});




}
/// @nodoc
class __$StoreHomeKindCopyWithImpl<$Res>
    implements _$StoreHomeKindCopyWith<$Res> {
  __$StoreHomeKindCopyWithImpl(this._self, this._then);

  final _StoreHomeKind _self;
  final $Res Function(_StoreHomeKind) _then;

/// Create a copy of StoreHomeKind
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nameWithArticle = null,}) {
  return _then(_StoreHomeKind(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameWithArticle: null == nameWithArticle ? _self.nameWithArticle : nameWithArticle // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
