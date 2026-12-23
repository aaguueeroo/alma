// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'store_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StoreSettings {

/// The age each life stage starts at.
 Map<LifeStage, int> get lifeStages; Map<StoreEffectType, double> get effectCaps; List<StoreHomeKind> get homeKinds; double get objectResaleShare; double get homeSellingCostShare;
/// Create a copy of StoreSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreSettingsCopyWith<StoreSettings> get copyWith => _$StoreSettingsCopyWithImpl<StoreSettings>(this as StoreSettings, _$identity);

  /// Serializes this StoreSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreSettings&&const DeepCollectionEquality().equals(other.lifeStages, lifeStages)&&const DeepCollectionEquality().equals(other.effectCaps, effectCaps)&&const DeepCollectionEquality().equals(other.homeKinds, homeKinds)&&(identical(other.objectResaleShare, objectResaleShare) || other.objectResaleShare == objectResaleShare)&&(identical(other.homeSellingCostShare, homeSellingCostShare) || other.homeSellingCostShare == homeSellingCostShare));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(lifeStages),const DeepCollectionEquality().hash(effectCaps),const DeepCollectionEquality().hash(homeKinds),objectResaleShare,homeSellingCostShare);

@override
String toString() {
  return 'StoreSettings(lifeStages: $lifeStages, effectCaps: $effectCaps, homeKinds: $homeKinds, objectResaleShare: $objectResaleShare, homeSellingCostShare: $homeSellingCostShare)';
}


}

/// @nodoc
abstract mixin class $StoreSettingsCopyWith<$Res>  {
  factory $StoreSettingsCopyWith(StoreSettings value, $Res Function(StoreSettings) _then) = _$StoreSettingsCopyWithImpl;
@useResult
$Res call({
 Map<LifeStage, int> lifeStages, Map<StoreEffectType, double> effectCaps, List<StoreHomeKind> homeKinds, double objectResaleShare, double homeSellingCostShare
});




}
/// @nodoc
class _$StoreSettingsCopyWithImpl<$Res>
    implements $StoreSettingsCopyWith<$Res> {
  _$StoreSettingsCopyWithImpl(this._self, this._then);

  final StoreSettings _self;
  final $Res Function(StoreSettings) _then;

/// Create a copy of StoreSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lifeStages = null,Object? effectCaps = null,Object? homeKinds = null,Object? objectResaleShare = null,Object? homeSellingCostShare = null,}) {
  return _then(_self.copyWith(
lifeStages: null == lifeStages ? _self.lifeStages : lifeStages // ignore: cast_nullable_to_non_nullable
as Map<LifeStage, int>,effectCaps: null == effectCaps ? _self.effectCaps : effectCaps // ignore: cast_nullable_to_non_nullable
as Map<StoreEffectType, double>,homeKinds: null == homeKinds ? _self.homeKinds : homeKinds // ignore: cast_nullable_to_non_nullable
as List<StoreHomeKind>,objectResaleShare: null == objectResaleShare ? _self.objectResaleShare : objectResaleShare // ignore: cast_nullable_to_non_nullable
as double,homeSellingCostShare: null == homeSellingCostShare ? _self.homeSellingCostShare : homeSellingCostShare // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [StoreSettings].
extension StoreSettingsPatterns on StoreSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoreSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoreSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoreSettings value)  $default,){
final _that = this;
switch (_that) {
case _StoreSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoreSettings value)?  $default,){
final _that = this;
switch (_that) {
case _StoreSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<LifeStage, int> lifeStages,  Map<StoreEffectType, double> effectCaps,  List<StoreHomeKind> homeKinds,  double objectResaleShare,  double homeSellingCostShare)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoreSettings() when $default != null:
return $default(_that.lifeStages,_that.effectCaps,_that.homeKinds,_that.objectResaleShare,_that.homeSellingCostShare);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<LifeStage, int> lifeStages,  Map<StoreEffectType, double> effectCaps,  List<StoreHomeKind> homeKinds,  double objectResaleShare,  double homeSellingCostShare)  $default,) {final _that = this;
switch (_that) {
case _StoreSettings():
return $default(_that.lifeStages,_that.effectCaps,_that.homeKinds,_that.objectResaleShare,_that.homeSellingCostShare);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<LifeStage, int> lifeStages,  Map<StoreEffectType, double> effectCaps,  List<StoreHomeKind> homeKinds,  double objectResaleShare,  double homeSellingCostShare)?  $default,) {final _that = this;
switch (_that) {
case _StoreSettings() when $default != null:
return $default(_that.lifeStages,_that.effectCaps,_that.homeKinds,_that.objectResaleShare,_that.homeSellingCostShare);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StoreSettings implements StoreSettings {
  const _StoreSettings({required final  Map<LifeStage, int> lifeStages, final  Map<StoreEffectType, double> effectCaps = const {}, final  List<StoreHomeKind> homeKinds = const [], this.objectResaleShare = 0.5, this.homeSellingCostShare = 0.05}): _lifeStages = lifeStages,_effectCaps = effectCaps,_homeKinds = homeKinds;
  factory _StoreSettings.fromJson(Map<String, dynamic> json) => _$StoreSettingsFromJson(json);

/// The age each life stage starts at.
 final  Map<LifeStage, int> _lifeStages;
/// The age each life stage starts at.
@override Map<LifeStage, int> get lifeStages {
  if (_lifeStages is EqualUnmodifiableMapView) return _lifeStages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_lifeStages);
}

 final  Map<StoreEffectType, double> _effectCaps;
@override@JsonKey() Map<StoreEffectType, double> get effectCaps {
  if (_effectCaps is EqualUnmodifiableMapView) return _effectCaps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_effectCaps);
}

 final  List<StoreHomeKind> _homeKinds;
@override@JsonKey() List<StoreHomeKind> get homeKinds {
  if (_homeKinds is EqualUnmodifiableListView) return _homeKinds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_homeKinds);
}

@override@JsonKey() final  double objectResaleShare;
@override@JsonKey() final  double homeSellingCostShare;

/// Create a copy of StoreSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoreSettingsCopyWith<_StoreSettings> get copyWith => __$StoreSettingsCopyWithImpl<_StoreSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StoreSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoreSettings&&const DeepCollectionEquality().equals(other._lifeStages, _lifeStages)&&const DeepCollectionEquality().equals(other._effectCaps, _effectCaps)&&const DeepCollectionEquality().equals(other._homeKinds, _homeKinds)&&(identical(other.objectResaleShare, objectResaleShare) || other.objectResaleShare == objectResaleShare)&&(identical(other.homeSellingCostShare, homeSellingCostShare) || other.homeSellingCostShare == homeSellingCostShare));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_lifeStages),const DeepCollectionEquality().hash(_effectCaps),const DeepCollectionEquality().hash(_homeKinds),objectResaleShare,homeSellingCostShare);

@override
String toString() {
  return 'StoreSettings(lifeStages: $lifeStages, effectCaps: $effectCaps, homeKinds: $homeKinds, objectResaleShare: $objectResaleShare, homeSellingCostShare: $homeSellingCostShare)';
}


}

/// @nodoc
abstract mixin class _$StoreSettingsCopyWith<$Res> implements $StoreSettingsCopyWith<$Res> {
  factory _$StoreSettingsCopyWith(_StoreSettings value, $Res Function(_StoreSettings) _then) = __$StoreSettingsCopyWithImpl;
@override @useResult
$Res call({
 Map<LifeStage, int> lifeStages, Map<StoreEffectType, double> effectCaps, List<StoreHomeKind> homeKinds, double objectResaleShare, double homeSellingCostShare
});




}
/// @nodoc
class __$StoreSettingsCopyWithImpl<$Res>
    implements _$StoreSettingsCopyWith<$Res> {
  __$StoreSettingsCopyWithImpl(this._self, this._then);

  final _StoreSettings _self;
  final $Res Function(_StoreSettings) _then;

/// Create a copy of StoreSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lifeStages = null,Object? effectCaps = null,Object? homeKinds = null,Object? objectResaleShare = null,Object? homeSellingCostShare = null,}) {
  return _then(_StoreSettings(
lifeStages: null == lifeStages ? _self._lifeStages : lifeStages // ignore: cast_nullable_to_non_nullable
as Map<LifeStage, int>,effectCaps: null == effectCaps ? _self._effectCaps : effectCaps // ignore: cast_nullable_to_non_nullable
as Map<StoreEffectType, double>,homeKinds: null == homeKinds ? _self._homeKinds : homeKinds // ignore: cast_nullable_to_non_nullable
as List<StoreHomeKind>,objectResaleShare: null == objectResaleShare ? _self.objectResaleShare : objectResaleShare // ignore: cast_nullable_to_non_nullable
as double,homeSellingCostShare: null == homeSellingCostShare ? _self.homeSellingCostShare : homeSellingCostShare // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
