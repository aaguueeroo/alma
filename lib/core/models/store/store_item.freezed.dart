// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'store_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StoreItem {

 String get id; String get name; String get nameWithArticle; String get description; StoreShelf get shelf; StoreItemKind get kind; StoreUnlock get unlock; int get price; int get yearlyCost; int? get lastsYears;/// Homes: how many spaces they have for home objects.
 int get spaces;/// Homes: the kinds of home they count as.
 List<String> get homeKinds;/// Home objects: how many spaces they take up.
 int get spacesNeeded;/// Home objects: the kind of home they need.
 String? get requiredHomeKind; List<StoreEffect> get effects;
/// Create a copy of StoreItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreItemCopyWith<StoreItem> get copyWith => _$StoreItemCopyWithImpl<StoreItem>(this as StoreItem, _$identity);

  /// Serializes this StoreItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameWithArticle, nameWithArticle) || other.nameWithArticle == nameWithArticle)&&(identical(other.description, description) || other.description == description)&&(identical(other.shelf, shelf) || other.shelf == shelf)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.unlock, unlock) || other.unlock == unlock)&&(identical(other.price, price) || other.price == price)&&(identical(other.yearlyCost, yearlyCost) || other.yearlyCost == yearlyCost)&&(identical(other.lastsYears, lastsYears) || other.lastsYears == lastsYears)&&(identical(other.spaces, spaces) || other.spaces == spaces)&&const DeepCollectionEquality().equals(other.homeKinds, homeKinds)&&(identical(other.spacesNeeded, spacesNeeded) || other.spacesNeeded == spacesNeeded)&&(identical(other.requiredHomeKind, requiredHomeKind) || other.requiredHomeKind == requiredHomeKind)&&const DeepCollectionEquality().equals(other.effects, effects));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,nameWithArticle,description,shelf,kind,unlock,price,yearlyCost,lastsYears,spaces,const DeepCollectionEquality().hash(homeKinds),spacesNeeded,requiredHomeKind,const DeepCollectionEquality().hash(effects));

@override
String toString() {
  return 'StoreItem(id: $id, name: $name, nameWithArticle: $nameWithArticle, description: $description, shelf: $shelf, kind: $kind, unlock: $unlock, price: $price, yearlyCost: $yearlyCost, lastsYears: $lastsYears, spaces: $spaces, homeKinds: $homeKinds, spacesNeeded: $spacesNeeded, requiredHomeKind: $requiredHomeKind, effects: $effects)';
}


}

/// @nodoc
abstract mixin class $StoreItemCopyWith<$Res>  {
  factory $StoreItemCopyWith(StoreItem value, $Res Function(StoreItem) _then) = _$StoreItemCopyWithImpl;
@useResult
$Res call({
 String id, String name, String nameWithArticle, String description, StoreShelf shelf, StoreItemKind kind, StoreUnlock unlock, int price, int yearlyCost, int? lastsYears, int spaces, List<String> homeKinds, int spacesNeeded, String? requiredHomeKind, List<StoreEffect> effects
});


$StoreUnlockCopyWith<$Res> get unlock;

}
/// @nodoc
class _$StoreItemCopyWithImpl<$Res>
    implements $StoreItemCopyWith<$Res> {
  _$StoreItemCopyWithImpl(this._self, this._then);

  final StoreItem _self;
  final $Res Function(StoreItem) _then;

/// Create a copy of StoreItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? nameWithArticle = null,Object? description = null,Object? shelf = null,Object? kind = null,Object? unlock = null,Object? price = null,Object? yearlyCost = null,Object? lastsYears = freezed,Object? spaces = null,Object? homeKinds = null,Object? spacesNeeded = null,Object? requiredHomeKind = freezed,Object? effects = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameWithArticle: null == nameWithArticle ? _self.nameWithArticle : nameWithArticle // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,shelf: null == shelf ? _self.shelf : shelf // ignore: cast_nullable_to_non_nullable
as StoreShelf,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as StoreItemKind,unlock: null == unlock ? _self.unlock : unlock // ignore: cast_nullable_to_non_nullable
as StoreUnlock,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,yearlyCost: null == yearlyCost ? _self.yearlyCost : yearlyCost // ignore: cast_nullable_to_non_nullable
as int,lastsYears: freezed == lastsYears ? _self.lastsYears : lastsYears // ignore: cast_nullable_to_non_nullable
as int?,spaces: null == spaces ? _self.spaces : spaces // ignore: cast_nullable_to_non_nullable
as int,homeKinds: null == homeKinds ? _self.homeKinds : homeKinds // ignore: cast_nullable_to_non_nullable
as List<String>,spacesNeeded: null == spacesNeeded ? _self.spacesNeeded : spacesNeeded // ignore: cast_nullable_to_non_nullable
as int,requiredHomeKind: freezed == requiredHomeKind ? _self.requiredHomeKind : requiredHomeKind // ignore: cast_nullable_to_non_nullable
as String?,effects: null == effects ? _self.effects : effects // ignore: cast_nullable_to_non_nullable
as List<StoreEffect>,
  ));
}
/// Create a copy of StoreItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StoreUnlockCopyWith<$Res> get unlock {
  
  return $StoreUnlockCopyWith<$Res>(_self.unlock, (value) {
    return _then(_self.copyWith(unlock: value));
  });
}
}


/// Adds pattern-matching-related methods to [StoreItem].
extension StoreItemPatterns on StoreItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoreItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoreItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoreItem value)  $default,){
final _that = this;
switch (_that) {
case _StoreItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoreItem value)?  $default,){
final _that = this;
switch (_that) {
case _StoreItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String nameWithArticle,  String description,  StoreShelf shelf,  StoreItemKind kind,  StoreUnlock unlock,  int price,  int yearlyCost,  int? lastsYears,  int spaces,  List<String> homeKinds,  int spacesNeeded,  String? requiredHomeKind,  List<StoreEffect> effects)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoreItem() when $default != null:
return $default(_that.id,_that.name,_that.nameWithArticle,_that.description,_that.shelf,_that.kind,_that.unlock,_that.price,_that.yearlyCost,_that.lastsYears,_that.spaces,_that.homeKinds,_that.spacesNeeded,_that.requiredHomeKind,_that.effects);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String nameWithArticle,  String description,  StoreShelf shelf,  StoreItemKind kind,  StoreUnlock unlock,  int price,  int yearlyCost,  int? lastsYears,  int spaces,  List<String> homeKinds,  int spacesNeeded,  String? requiredHomeKind,  List<StoreEffect> effects)  $default,) {final _that = this;
switch (_that) {
case _StoreItem():
return $default(_that.id,_that.name,_that.nameWithArticle,_that.description,_that.shelf,_that.kind,_that.unlock,_that.price,_that.yearlyCost,_that.lastsYears,_that.spaces,_that.homeKinds,_that.spacesNeeded,_that.requiredHomeKind,_that.effects);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String nameWithArticle,  String description,  StoreShelf shelf,  StoreItemKind kind,  StoreUnlock unlock,  int price,  int yearlyCost,  int? lastsYears,  int spaces,  List<String> homeKinds,  int spacesNeeded,  String? requiredHomeKind,  List<StoreEffect> effects)?  $default,) {final _that = this;
switch (_that) {
case _StoreItem() when $default != null:
return $default(_that.id,_that.name,_that.nameWithArticle,_that.description,_that.shelf,_that.kind,_that.unlock,_that.price,_that.yearlyCost,_that.lastsYears,_that.spaces,_that.homeKinds,_that.spacesNeeded,_that.requiredHomeKind,_that.effects);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StoreItem extends StoreItem {
  const _StoreItem({required this.id, required this.name, required this.nameWithArticle, required this.description, required this.shelf, required this.kind, this.unlock = const StoreUnlock(), this.price = 0, this.yearlyCost = 0, this.lastsYears, this.spaces = 0, final  List<String> homeKinds = const [], this.spacesNeeded = 0, this.requiredHomeKind, final  List<StoreEffect> effects = const []}): _homeKinds = homeKinds,_effects = effects,super._();
  factory _StoreItem.fromJson(Map<String, dynamic> json) => _$StoreItemFromJson(json);

@override final  String id;
@override final  String name;
@override final  String nameWithArticle;
@override final  String description;
@override final  StoreShelf shelf;
@override final  StoreItemKind kind;
@override@JsonKey() final  StoreUnlock unlock;
@override@JsonKey() final  int price;
@override@JsonKey() final  int yearlyCost;
@override final  int? lastsYears;
/// Homes: how many spaces they have for home objects.
@override@JsonKey() final  int spaces;
/// Homes: the kinds of home they count as.
 final  List<String> _homeKinds;
/// Homes: the kinds of home they count as.
@override@JsonKey() List<String> get homeKinds {
  if (_homeKinds is EqualUnmodifiableListView) return _homeKinds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_homeKinds);
}

/// Home objects: how many spaces they take up.
@override@JsonKey() final  int spacesNeeded;
/// Home objects: the kind of home they need.
@override final  String? requiredHomeKind;
 final  List<StoreEffect> _effects;
@override@JsonKey() List<StoreEffect> get effects {
  if (_effects is EqualUnmodifiableListView) return _effects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_effects);
}


/// Create a copy of StoreItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoreItemCopyWith<_StoreItem> get copyWith => __$StoreItemCopyWithImpl<_StoreItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StoreItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoreItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameWithArticle, nameWithArticle) || other.nameWithArticle == nameWithArticle)&&(identical(other.description, description) || other.description == description)&&(identical(other.shelf, shelf) || other.shelf == shelf)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.unlock, unlock) || other.unlock == unlock)&&(identical(other.price, price) || other.price == price)&&(identical(other.yearlyCost, yearlyCost) || other.yearlyCost == yearlyCost)&&(identical(other.lastsYears, lastsYears) || other.lastsYears == lastsYears)&&(identical(other.spaces, spaces) || other.spaces == spaces)&&const DeepCollectionEquality().equals(other._homeKinds, _homeKinds)&&(identical(other.spacesNeeded, spacesNeeded) || other.spacesNeeded == spacesNeeded)&&(identical(other.requiredHomeKind, requiredHomeKind) || other.requiredHomeKind == requiredHomeKind)&&const DeepCollectionEquality().equals(other._effects, _effects));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,nameWithArticle,description,shelf,kind,unlock,price,yearlyCost,lastsYears,spaces,const DeepCollectionEquality().hash(_homeKinds),spacesNeeded,requiredHomeKind,const DeepCollectionEquality().hash(_effects));

@override
String toString() {
  return 'StoreItem(id: $id, name: $name, nameWithArticle: $nameWithArticle, description: $description, shelf: $shelf, kind: $kind, unlock: $unlock, price: $price, yearlyCost: $yearlyCost, lastsYears: $lastsYears, spaces: $spaces, homeKinds: $homeKinds, spacesNeeded: $spacesNeeded, requiredHomeKind: $requiredHomeKind, effects: $effects)';
}


}

/// @nodoc
abstract mixin class _$StoreItemCopyWith<$Res> implements $StoreItemCopyWith<$Res> {
  factory _$StoreItemCopyWith(_StoreItem value, $Res Function(_StoreItem) _then) = __$StoreItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String nameWithArticle, String description, StoreShelf shelf, StoreItemKind kind, StoreUnlock unlock, int price, int yearlyCost, int? lastsYears, int spaces, List<String> homeKinds, int spacesNeeded, String? requiredHomeKind, List<StoreEffect> effects
});


@override $StoreUnlockCopyWith<$Res> get unlock;

}
/// @nodoc
class __$StoreItemCopyWithImpl<$Res>
    implements _$StoreItemCopyWith<$Res> {
  __$StoreItemCopyWithImpl(this._self, this._then);

  final _StoreItem _self;
  final $Res Function(_StoreItem) _then;

/// Create a copy of StoreItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? nameWithArticle = null,Object? description = null,Object? shelf = null,Object? kind = null,Object? unlock = null,Object? price = null,Object? yearlyCost = null,Object? lastsYears = freezed,Object? spaces = null,Object? homeKinds = null,Object? spacesNeeded = null,Object? requiredHomeKind = freezed,Object? effects = null,}) {
  return _then(_StoreItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameWithArticle: null == nameWithArticle ? _self.nameWithArticle : nameWithArticle // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,shelf: null == shelf ? _self.shelf : shelf // ignore: cast_nullable_to_non_nullable
as StoreShelf,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as StoreItemKind,unlock: null == unlock ? _self.unlock : unlock // ignore: cast_nullable_to_non_nullable
as StoreUnlock,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,yearlyCost: null == yearlyCost ? _self.yearlyCost : yearlyCost // ignore: cast_nullable_to_non_nullable
as int,lastsYears: freezed == lastsYears ? _self.lastsYears : lastsYears // ignore: cast_nullable_to_non_nullable
as int?,spaces: null == spaces ? _self.spaces : spaces // ignore: cast_nullable_to_non_nullable
as int,homeKinds: null == homeKinds ? _self._homeKinds : homeKinds // ignore: cast_nullable_to_non_nullable
as List<String>,spacesNeeded: null == spacesNeeded ? _self.spacesNeeded : spacesNeeded // ignore: cast_nullable_to_non_nullable
as int,requiredHomeKind: freezed == requiredHomeKind ? _self.requiredHomeKind : requiredHomeKind // ignore: cast_nullable_to_non_nullable
as String?,effects: null == effects ? _self._effects : effects // ignore: cast_nullable_to_non_nullable
as List<StoreEffect>,
  ));
}

/// Create a copy of StoreItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StoreUnlockCopyWith<$Res> get unlock {
  
  return $StoreUnlockCopyWith<$Res>(_self.unlock, (value) {
    return _then(_self.copyWith(unlock: value));
  });
}
}

// dart format on
