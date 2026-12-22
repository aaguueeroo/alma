// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'owned_store_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OwnedStoreItem {

 String get itemId; int get pricePaid; int get boughtYear;
/// Create a copy of OwnedStoreItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OwnedStoreItemCopyWith<OwnedStoreItem> get copyWith => _$OwnedStoreItemCopyWithImpl<OwnedStoreItem>(this as OwnedStoreItem, _$identity);

  /// Serializes this OwnedStoreItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OwnedStoreItem&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.pricePaid, pricePaid) || other.pricePaid == pricePaid)&&(identical(other.boughtYear, boughtYear) || other.boughtYear == boughtYear));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,itemId,pricePaid,boughtYear);

@override
String toString() {
  return 'OwnedStoreItem(itemId: $itemId, pricePaid: $pricePaid, boughtYear: $boughtYear)';
}


}

/// @nodoc
abstract mixin class $OwnedStoreItemCopyWith<$Res>  {
  factory $OwnedStoreItemCopyWith(OwnedStoreItem value, $Res Function(OwnedStoreItem) _then) = _$OwnedStoreItemCopyWithImpl;
@useResult
$Res call({
 String itemId, int pricePaid, int boughtYear
});




}
/// @nodoc
class _$OwnedStoreItemCopyWithImpl<$Res>
    implements $OwnedStoreItemCopyWith<$Res> {
  _$OwnedStoreItemCopyWithImpl(this._self, this._then);

  final OwnedStoreItem _self;
  final $Res Function(OwnedStoreItem) _then;

/// Create a copy of OwnedStoreItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemId = null,Object? pricePaid = null,Object? boughtYear = null,}) {
  return _then(_self.copyWith(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,pricePaid: null == pricePaid ? _self.pricePaid : pricePaid // ignore: cast_nullable_to_non_nullable
as int,boughtYear: null == boughtYear ? _self.boughtYear : boughtYear // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [OwnedStoreItem].
extension OwnedStoreItemPatterns on OwnedStoreItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OwnedStoreItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OwnedStoreItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OwnedStoreItem value)  $default,){
final _that = this;
switch (_that) {
case _OwnedStoreItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OwnedStoreItem value)?  $default,){
final _that = this;
switch (_that) {
case _OwnedStoreItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String itemId,  int pricePaid,  int boughtYear)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OwnedStoreItem() when $default != null:
return $default(_that.itemId,_that.pricePaid,_that.boughtYear);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String itemId,  int pricePaid,  int boughtYear)  $default,) {final _that = this;
switch (_that) {
case _OwnedStoreItem():
return $default(_that.itemId,_that.pricePaid,_that.boughtYear);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String itemId,  int pricePaid,  int boughtYear)?  $default,) {final _that = this;
switch (_that) {
case _OwnedStoreItem() when $default != null:
return $default(_that.itemId,_that.pricePaid,_that.boughtYear);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OwnedStoreItem extends OwnedStoreItem {
  const _OwnedStoreItem({required this.itemId, this.pricePaid = 0, required this.boughtYear}): super._();
  factory _OwnedStoreItem.fromJson(Map<String, dynamic> json) => _$OwnedStoreItemFromJson(json);

@override final  String itemId;
@override@JsonKey() final  int pricePaid;
@override final  int boughtYear;

/// Create a copy of OwnedStoreItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OwnedStoreItemCopyWith<_OwnedStoreItem> get copyWith => __$OwnedStoreItemCopyWithImpl<_OwnedStoreItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OwnedStoreItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OwnedStoreItem&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.pricePaid, pricePaid) || other.pricePaid == pricePaid)&&(identical(other.boughtYear, boughtYear) || other.boughtYear == boughtYear));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,itemId,pricePaid,boughtYear);

@override
String toString() {
  return 'OwnedStoreItem(itemId: $itemId, pricePaid: $pricePaid, boughtYear: $boughtYear)';
}


}

/// @nodoc
abstract mixin class _$OwnedStoreItemCopyWith<$Res> implements $OwnedStoreItemCopyWith<$Res> {
  factory _$OwnedStoreItemCopyWith(_OwnedStoreItem value, $Res Function(_OwnedStoreItem) _then) = __$OwnedStoreItemCopyWithImpl;
@override @useResult
$Res call({
 String itemId, int pricePaid, int boughtYear
});




}
/// @nodoc
class __$OwnedStoreItemCopyWithImpl<$Res>
    implements _$OwnedStoreItemCopyWith<$Res> {
  __$OwnedStoreItemCopyWithImpl(this._self, this._then);

  final _OwnedStoreItem _self;
  final $Res Function(_OwnedStoreItem) _then;

/// Create a copy of OwnedStoreItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemId = null,Object? pricePaid = null,Object? boughtYear = null,}) {
  return _then(_OwnedStoreItem(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,pricePaid: null == pricePaid ? _self.pricePaid : pricePaid // ignore: cast_nullable_to_non_nullable
as int,boughtYear: null == boughtYear ? _self.boughtYear : boughtYear // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
