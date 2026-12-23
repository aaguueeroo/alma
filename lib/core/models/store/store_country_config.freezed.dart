// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'store_country_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StoreCountryConfig {

 String get countryCode; String get currencySymbol;/// How much the value of an owned home changes each year.
 double get homeYearlyRate;/// The value of a home never goes under this share of its price.
 double get homeMinValueShare;
/// Create a copy of StoreCountryConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreCountryConfigCopyWith<StoreCountryConfig> get copyWith => _$StoreCountryConfigCopyWithImpl<StoreCountryConfig>(this as StoreCountryConfig, _$identity);

  /// Serializes this StoreCountryConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreCountryConfig&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.currencySymbol, currencySymbol) || other.currencySymbol == currencySymbol)&&(identical(other.homeYearlyRate, homeYearlyRate) || other.homeYearlyRate == homeYearlyRate)&&(identical(other.homeMinValueShare, homeMinValueShare) || other.homeMinValueShare == homeMinValueShare));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,countryCode,currencySymbol,homeYearlyRate,homeMinValueShare);

@override
String toString() {
  return 'StoreCountryConfig(countryCode: $countryCode, currencySymbol: $currencySymbol, homeYearlyRate: $homeYearlyRate, homeMinValueShare: $homeMinValueShare)';
}


}

/// @nodoc
abstract mixin class $StoreCountryConfigCopyWith<$Res>  {
  factory $StoreCountryConfigCopyWith(StoreCountryConfig value, $Res Function(StoreCountryConfig) _then) = _$StoreCountryConfigCopyWithImpl;
@useResult
$Res call({
 String countryCode, String currencySymbol, double homeYearlyRate, double homeMinValueShare
});




}
/// @nodoc
class _$StoreCountryConfigCopyWithImpl<$Res>
    implements $StoreCountryConfigCopyWith<$Res> {
  _$StoreCountryConfigCopyWithImpl(this._self, this._then);

  final StoreCountryConfig _self;
  final $Res Function(StoreCountryConfig) _then;

/// Create a copy of StoreCountryConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? countryCode = null,Object? currencySymbol = null,Object? homeYearlyRate = null,Object? homeMinValueShare = null,}) {
  return _then(_self.copyWith(
countryCode: null == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String,currencySymbol: null == currencySymbol ? _self.currencySymbol : currencySymbol // ignore: cast_nullable_to_non_nullable
as String,homeYearlyRate: null == homeYearlyRate ? _self.homeYearlyRate : homeYearlyRate // ignore: cast_nullable_to_non_nullable
as double,homeMinValueShare: null == homeMinValueShare ? _self.homeMinValueShare : homeMinValueShare // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [StoreCountryConfig].
extension StoreCountryConfigPatterns on StoreCountryConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoreCountryConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoreCountryConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoreCountryConfig value)  $default,){
final _that = this;
switch (_that) {
case _StoreCountryConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoreCountryConfig value)?  $default,){
final _that = this;
switch (_that) {
case _StoreCountryConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String countryCode,  String currencySymbol,  double homeYearlyRate,  double homeMinValueShare)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoreCountryConfig() when $default != null:
return $default(_that.countryCode,_that.currencySymbol,_that.homeYearlyRate,_that.homeMinValueShare);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String countryCode,  String currencySymbol,  double homeYearlyRate,  double homeMinValueShare)  $default,) {final _that = this;
switch (_that) {
case _StoreCountryConfig():
return $default(_that.countryCode,_that.currencySymbol,_that.homeYearlyRate,_that.homeMinValueShare);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String countryCode,  String currencySymbol,  double homeYearlyRate,  double homeMinValueShare)?  $default,) {final _that = this;
switch (_that) {
case _StoreCountryConfig() when $default != null:
return $default(_that.countryCode,_that.currencySymbol,_that.homeYearlyRate,_that.homeMinValueShare);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StoreCountryConfig implements StoreCountryConfig {
  const _StoreCountryConfig({required this.countryCode, required this.currencySymbol, this.homeYearlyRate = 0.0, this.homeMinValueShare = 0.0});
  factory _StoreCountryConfig.fromJson(Map<String, dynamic> json) => _$StoreCountryConfigFromJson(json);

@override final  String countryCode;
@override final  String currencySymbol;
/// How much the value of an owned home changes each year.
@override@JsonKey() final  double homeYearlyRate;
/// The value of a home never goes under this share of its price.
@override@JsonKey() final  double homeMinValueShare;

/// Create a copy of StoreCountryConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoreCountryConfigCopyWith<_StoreCountryConfig> get copyWith => __$StoreCountryConfigCopyWithImpl<_StoreCountryConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StoreCountryConfigToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoreCountryConfig&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.currencySymbol, currencySymbol) || other.currencySymbol == currencySymbol)&&(identical(other.homeYearlyRate, homeYearlyRate) || other.homeYearlyRate == homeYearlyRate)&&(identical(other.homeMinValueShare, homeMinValueShare) || other.homeMinValueShare == homeMinValueShare));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,countryCode,currencySymbol,homeYearlyRate,homeMinValueShare);

@override
String toString() {
  return 'StoreCountryConfig(countryCode: $countryCode, currencySymbol: $currencySymbol, homeYearlyRate: $homeYearlyRate, homeMinValueShare: $homeMinValueShare)';
}


}

/// @nodoc
abstract mixin class _$StoreCountryConfigCopyWith<$Res> implements $StoreCountryConfigCopyWith<$Res> {
  factory _$StoreCountryConfigCopyWith(_StoreCountryConfig value, $Res Function(_StoreCountryConfig) _then) = __$StoreCountryConfigCopyWithImpl;
@override @useResult
$Res call({
 String countryCode, String currencySymbol, double homeYearlyRate, double homeMinValueShare
});




}
/// @nodoc
class __$StoreCountryConfigCopyWithImpl<$Res>
    implements _$StoreCountryConfigCopyWith<$Res> {
  __$StoreCountryConfigCopyWithImpl(this._self, this._then);

  final _StoreCountryConfig _self;
  final $Res Function(_StoreCountryConfig) _then;

/// Create a copy of StoreCountryConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? countryCode = null,Object? currencySymbol = null,Object? homeYearlyRate = null,Object? homeMinValueShare = null,}) {
  return _then(_StoreCountryConfig(
countryCode: null == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String,currencySymbol: null == currencySymbol ? _self.currencySymbol : currencySymbol // ignore: cast_nullable_to_non_nullable
as String,homeYearlyRate: null == homeYearlyRate ? _self.homeYearlyRate : homeYearlyRate // ignore: cast_nullable_to_non_nullable
as double,homeMinValueShare: null == homeMinValueShare ? _self.homeMinValueShare : homeMinValueShare // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
