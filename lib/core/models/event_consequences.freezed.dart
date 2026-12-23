// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_consequences.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EventConsequences {

 Map<SkillType, int> get skillChanges; Map<HiddenMetricType, double> get hiddenMetricChanges; int get healthChange; int get moneyChange; Map<TraitType, double> get traitChance;/// Slot name to someone who enters the life with this outcome. The rest of
/// the outcome can name that slot like the ones of the event's cast.
 Map<String, EventNewPerson> get newPeople;/// Cast slot name to the change in that relationship's value.
 Map<String, int> get relationshipChanges;/// Cast slot name to the type that relationship becomes.
 Map<String, String> get relationshipTypeChanges;/// Cast slot names of the people who leave the player's life.
 List<String> get relationshipEnds;/// Cast slot name to whether that person lives with the player from now on.
 Map<String, bool> get cohabitingChanges;/// Cast slot names of the people who die.
 List<String> get castDeaths;/// Changes one relationship by NPC id. Events written for the current
/// format use [relationshipChanges] instead.
 String? get relationshipTargetId; int get relationshipChange; String? get unlockEventId; bool get causesDeath; List<MoralImpactTemplate> get moralImpactTemplates;
/// Create a copy of EventConsequences
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventConsequencesCopyWith<EventConsequences> get copyWith => _$EventConsequencesCopyWithImpl<EventConsequences>(this as EventConsequences, _$identity);

  /// Serializes this EventConsequences to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventConsequences&&const DeepCollectionEquality().equals(other.skillChanges, skillChanges)&&const DeepCollectionEquality().equals(other.hiddenMetricChanges, hiddenMetricChanges)&&(identical(other.healthChange, healthChange) || other.healthChange == healthChange)&&(identical(other.moneyChange, moneyChange) || other.moneyChange == moneyChange)&&const DeepCollectionEquality().equals(other.traitChance, traitChance)&&const DeepCollectionEquality().equals(other.newPeople, newPeople)&&const DeepCollectionEquality().equals(other.relationshipChanges, relationshipChanges)&&const DeepCollectionEquality().equals(other.relationshipTypeChanges, relationshipTypeChanges)&&const DeepCollectionEquality().equals(other.relationshipEnds, relationshipEnds)&&const DeepCollectionEquality().equals(other.cohabitingChanges, cohabitingChanges)&&const DeepCollectionEquality().equals(other.castDeaths, castDeaths)&&(identical(other.relationshipTargetId, relationshipTargetId) || other.relationshipTargetId == relationshipTargetId)&&(identical(other.relationshipChange, relationshipChange) || other.relationshipChange == relationshipChange)&&(identical(other.unlockEventId, unlockEventId) || other.unlockEventId == unlockEventId)&&(identical(other.causesDeath, causesDeath) || other.causesDeath == causesDeath)&&const DeepCollectionEquality().equals(other.moralImpactTemplates, moralImpactTemplates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(skillChanges),const DeepCollectionEquality().hash(hiddenMetricChanges),healthChange,moneyChange,const DeepCollectionEquality().hash(traitChance),const DeepCollectionEquality().hash(newPeople),const DeepCollectionEquality().hash(relationshipChanges),const DeepCollectionEquality().hash(relationshipTypeChanges),const DeepCollectionEquality().hash(relationshipEnds),const DeepCollectionEquality().hash(cohabitingChanges),const DeepCollectionEquality().hash(castDeaths),relationshipTargetId,relationshipChange,unlockEventId,causesDeath,const DeepCollectionEquality().hash(moralImpactTemplates));

@override
String toString() {
  return 'EventConsequences(skillChanges: $skillChanges, hiddenMetricChanges: $hiddenMetricChanges, healthChange: $healthChange, moneyChange: $moneyChange, traitChance: $traitChance, newPeople: $newPeople, relationshipChanges: $relationshipChanges, relationshipTypeChanges: $relationshipTypeChanges, relationshipEnds: $relationshipEnds, cohabitingChanges: $cohabitingChanges, castDeaths: $castDeaths, relationshipTargetId: $relationshipTargetId, relationshipChange: $relationshipChange, unlockEventId: $unlockEventId, causesDeath: $causesDeath, moralImpactTemplates: $moralImpactTemplates)';
}


}

/// @nodoc
abstract mixin class $EventConsequencesCopyWith<$Res>  {
  factory $EventConsequencesCopyWith(EventConsequences value, $Res Function(EventConsequences) _then) = _$EventConsequencesCopyWithImpl;
@useResult
$Res call({
 Map<SkillType, int> skillChanges, Map<HiddenMetricType, double> hiddenMetricChanges, int healthChange, int moneyChange, Map<TraitType, double> traitChance, Map<String, EventNewPerson> newPeople, Map<String, int> relationshipChanges, Map<String, String> relationshipTypeChanges, List<String> relationshipEnds, Map<String, bool> cohabitingChanges, List<String> castDeaths, String? relationshipTargetId, int relationshipChange, String? unlockEventId, bool causesDeath, List<MoralImpactTemplate> moralImpactTemplates
});




}
/// @nodoc
class _$EventConsequencesCopyWithImpl<$Res>
    implements $EventConsequencesCopyWith<$Res> {
  _$EventConsequencesCopyWithImpl(this._self, this._then);

  final EventConsequences _self;
  final $Res Function(EventConsequences) _then;

/// Create a copy of EventConsequences
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? skillChanges = null,Object? hiddenMetricChanges = null,Object? healthChange = null,Object? moneyChange = null,Object? traitChance = null,Object? newPeople = null,Object? relationshipChanges = null,Object? relationshipTypeChanges = null,Object? relationshipEnds = null,Object? cohabitingChanges = null,Object? castDeaths = null,Object? relationshipTargetId = freezed,Object? relationshipChange = null,Object? unlockEventId = freezed,Object? causesDeath = null,Object? moralImpactTemplates = null,}) {
  return _then(_self.copyWith(
skillChanges: null == skillChanges ? _self.skillChanges : skillChanges // ignore: cast_nullable_to_non_nullable
as Map<SkillType, int>,hiddenMetricChanges: null == hiddenMetricChanges ? _self.hiddenMetricChanges : hiddenMetricChanges // ignore: cast_nullable_to_non_nullable
as Map<HiddenMetricType, double>,healthChange: null == healthChange ? _self.healthChange : healthChange // ignore: cast_nullable_to_non_nullable
as int,moneyChange: null == moneyChange ? _self.moneyChange : moneyChange // ignore: cast_nullable_to_non_nullable
as int,traitChance: null == traitChance ? _self.traitChance : traitChance // ignore: cast_nullable_to_non_nullable
as Map<TraitType, double>,newPeople: null == newPeople ? _self.newPeople : newPeople // ignore: cast_nullable_to_non_nullable
as Map<String, EventNewPerson>,relationshipChanges: null == relationshipChanges ? _self.relationshipChanges : relationshipChanges // ignore: cast_nullable_to_non_nullable
as Map<String, int>,relationshipTypeChanges: null == relationshipTypeChanges ? _self.relationshipTypeChanges : relationshipTypeChanges // ignore: cast_nullable_to_non_nullable
as Map<String, String>,relationshipEnds: null == relationshipEnds ? _self.relationshipEnds : relationshipEnds // ignore: cast_nullable_to_non_nullable
as List<String>,cohabitingChanges: null == cohabitingChanges ? _self.cohabitingChanges : cohabitingChanges // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,castDeaths: null == castDeaths ? _self.castDeaths : castDeaths // ignore: cast_nullable_to_non_nullable
as List<String>,relationshipTargetId: freezed == relationshipTargetId ? _self.relationshipTargetId : relationshipTargetId // ignore: cast_nullable_to_non_nullable
as String?,relationshipChange: null == relationshipChange ? _self.relationshipChange : relationshipChange // ignore: cast_nullable_to_non_nullable
as int,unlockEventId: freezed == unlockEventId ? _self.unlockEventId : unlockEventId // ignore: cast_nullable_to_non_nullable
as String?,causesDeath: null == causesDeath ? _self.causesDeath : causesDeath // ignore: cast_nullable_to_non_nullable
as bool,moralImpactTemplates: null == moralImpactTemplates ? _self.moralImpactTemplates : moralImpactTemplates // ignore: cast_nullable_to_non_nullable
as List<MoralImpactTemplate>,
  ));
}

}


/// Adds pattern-matching-related methods to [EventConsequences].
extension EventConsequencesPatterns on EventConsequences {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventConsequences value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventConsequences() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventConsequences value)  $default,){
final _that = this;
switch (_that) {
case _EventConsequences():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventConsequences value)?  $default,){
final _that = this;
switch (_that) {
case _EventConsequences() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<SkillType, int> skillChanges,  Map<HiddenMetricType, double> hiddenMetricChanges,  int healthChange,  int moneyChange,  Map<TraitType, double> traitChance,  Map<String, EventNewPerson> newPeople,  Map<String, int> relationshipChanges,  Map<String, String> relationshipTypeChanges,  List<String> relationshipEnds,  Map<String, bool> cohabitingChanges,  List<String> castDeaths,  String? relationshipTargetId,  int relationshipChange,  String? unlockEventId,  bool causesDeath,  List<MoralImpactTemplate> moralImpactTemplates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventConsequences() when $default != null:
return $default(_that.skillChanges,_that.hiddenMetricChanges,_that.healthChange,_that.moneyChange,_that.traitChance,_that.newPeople,_that.relationshipChanges,_that.relationshipTypeChanges,_that.relationshipEnds,_that.cohabitingChanges,_that.castDeaths,_that.relationshipTargetId,_that.relationshipChange,_that.unlockEventId,_that.causesDeath,_that.moralImpactTemplates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<SkillType, int> skillChanges,  Map<HiddenMetricType, double> hiddenMetricChanges,  int healthChange,  int moneyChange,  Map<TraitType, double> traitChance,  Map<String, EventNewPerson> newPeople,  Map<String, int> relationshipChanges,  Map<String, String> relationshipTypeChanges,  List<String> relationshipEnds,  Map<String, bool> cohabitingChanges,  List<String> castDeaths,  String? relationshipTargetId,  int relationshipChange,  String? unlockEventId,  bool causesDeath,  List<MoralImpactTemplate> moralImpactTemplates)  $default,) {final _that = this;
switch (_that) {
case _EventConsequences():
return $default(_that.skillChanges,_that.hiddenMetricChanges,_that.healthChange,_that.moneyChange,_that.traitChance,_that.newPeople,_that.relationshipChanges,_that.relationshipTypeChanges,_that.relationshipEnds,_that.cohabitingChanges,_that.castDeaths,_that.relationshipTargetId,_that.relationshipChange,_that.unlockEventId,_that.causesDeath,_that.moralImpactTemplates);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<SkillType, int> skillChanges,  Map<HiddenMetricType, double> hiddenMetricChanges,  int healthChange,  int moneyChange,  Map<TraitType, double> traitChance,  Map<String, EventNewPerson> newPeople,  Map<String, int> relationshipChanges,  Map<String, String> relationshipTypeChanges,  List<String> relationshipEnds,  Map<String, bool> cohabitingChanges,  List<String> castDeaths,  String? relationshipTargetId,  int relationshipChange,  String? unlockEventId,  bool causesDeath,  List<MoralImpactTemplate> moralImpactTemplates)?  $default,) {final _that = this;
switch (_that) {
case _EventConsequences() when $default != null:
return $default(_that.skillChanges,_that.hiddenMetricChanges,_that.healthChange,_that.moneyChange,_that.traitChance,_that.newPeople,_that.relationshipChanges,_that.relationshipTypeChanges,_that.relationshipEnds,_that.cohabitingChanges,_that.castDeaths,_that.relationshipTargetId,_that.relationshipChange,_that.unlockEventId,_that.causesDeath,_that.moralImpactTemplates);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventConsequences implements EventConsequences {
  const _EventConsequences({final  Map<SkillType, int> skillChanges = const {}, final  Map<HiddenMetricType, double> hiddenMetricChanges = const {}, this.healthChange = 0, this.moneyChange = 0, final  Map<TraitType, double> traitChance = const {}, final  Map<String, EventNewPerson> newPeople = const {}, final  Map<String, int> relationshipChanges = const {}, final  Map<String, String> relationshipTypeChanges = const {}, final  List<String> relationshipEnds = const [], final  Map<String, bool> cohabitingChanges = const {}, final  List<String> castDeaths = const [], this.relationshipTargetId, this.relationshipChange = 0, this.unlockEventId, this.causesDeath = false, final  List<MoralImpactTemplate> moralImpactTemplates = const []}): _skillChanges = skillChanges,_hiddenMetricChanges = hiddenMetricChanges,_traitChance = traitChance,_newPeople = newPeople,_relationshipChanges = relationshipChanges,_relationshipTypeChanges = relationshipTypeChanges,_relationshipEnds = relationshipEnds,_cohabitingChanges = cohabitingChanges,_castDeaths = castDeaths,_moralImpactTemplates = moralImpactTemplates;
  factory _EventConsequences.fromJson(Map<String, dynamic> json) => _$EventConsequencesFromJson(json);

 final  Map<SkillType, int> _skillChanges;
@override@JsonKey() Map<SkillType, int> get skillChanges {
  if (_skillChanges is EqualUnmodifiableMapView) return _skillChanges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_skillChanges);
}

 final  Map<HiddenMetricType, double> _hiddenMetricChanges;
@override@JsonKey() Map<HiddenMetricType, double> get hiddenMetricChanges {
  if (_hiddenMetricChanges is EqualUnmodifiableMapView) return _hiddenMetricChanges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_hiddenMetricChanges);
}

@override@JsonKey() final  int healthChange;
@override@JsonKey() final  int moneyChange;
 final  Map<TraitType, double> _traitChance;
@override@JsonKey() Map<TraitType, double> get traitChance {
  if (_traitChance is EqualUnmodifiableMapView) return _traitChance;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_traitChance);
}

/// Slot name to someone who enters the life with this outcome. The rest of
/// the outcome can name that slot like the ones of the event's cast.
 final  Map<String, EventNewPerson> _newPeople;
/// Slot name to someone who enters the life with this outcome. The rest of
/// the outcome can name that slot like the ones of the event's cast.
@override@JsonKey() Map<String, EventNewPerson> get newPeople {
  if (_newPeople is EqualUnmodifiableMapView) return _newPeople;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_newPeople);
}

/// Cast slot name to the change in that relationship's value.
 final  Map<String, int> _relationshipChanges;
/// Cast slot name to the change in that relationship's value.
@override@JsonKey() Map<String, int> get relationshipChanges {
  if (_relationshipChanges is EqualUnmodifiableMapView) return _relationshipChanges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_relationshipChanges);
}

/// Cast slot name to the type that relationship becomes.
 final  Map<String, String> _relationshipTypeChanges;
/// Cast slot name to the type that relationship becomes.
@override@JsonKey() Map<String, String> get relationshipTypeChanges {
  if (_relationshipTypeChanges is EqualUnmodifiableMapView) return _relationshipTypeChanges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_relationshipTypeChanges);
}

/// Cast slot names of the people who leave the player's life.
 final  List<String> _relationshipEnds;
/// Cast slot names of the people who leave the player's life.
@override@JsonKey() List<String> get relationshipEnds {
  if (_relationshipEnds is EqualUnmodifiableListView) return _relationshipEnds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_relationshipEnds);
}

/// Cast slot name to whether that person lives with the player from now on.
 final  Map<String, bool> _cohabitingChanges;
/// Cast slot name to whether that person lives with the player from now on.
@override@JsonKey() Map<String, bool> get cohabitingChanges {
  if (_cohabitingChanges is EqualUnmodifiableMapView) return _cohabitingChanges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_cohabitingChanges);
}

/// Cast slot names of the people who die.
 final  List<String> _castDeaths;
/// Cast slot names of the people who die.
@override@JsonKey() List<String> get castDeaths {
  if (_castDeaths is EqualUnmodifiableListView) return _castDeaths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_castDeaths);
}

/// Changes one relationship by NPC id. Events written for the current
/// format use [relationshipChanges] instead.
@override final  String? relationshipTargetId;
@override@JsonKey() final  int relationshipChange;
@override final  String? unlockEventId;
@override@JsonKey() final  bool causesDeath;
 final  List<MoralImpactTemplate> _moralImpactTemplates;
@override@JsonKey() List<MoralImpactTemplate> get moralImpactTemplates {
  if (_moralImpactTemplates is EqualUnmodifiableListView) return _moralImpactTemplates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_moralImpactTemplates);
}


/// Create a copy of EventConsequences
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventConsequencesCopyWith<_EventConsequences> get copyWith => __$EventConsequencesCopyWithImpl<_EventConsequences>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventConsequencesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventConsequences&&const DeepCollectionEquality().equals(other._skillChanges, _skillChanges)&&const DeepCollectionEquality().equals(other._hiddenMetricChanges, _hiddenMetricChanges)&&(identical(other.healthChange, healthChange) || other.healthChange == healthChange)&&(identical(other.moneyChange, moneyChange) || other.moneyChange == moneyChange)&&const DeepCollectionEquality().equals(other._traitChance, _traitChance)&&const DeepCollectionEquality().equals(other._newPeople, _newPeople)&&const DeepCollectionEquality().equals(other._relationshipChanges, _relationshipChanges)&&const DeepCollectionEquality().equals(other._relationshipTypeChanges, _relationshipTypeChanges)&&const DeepCollectionEquality().equals(other._relationshipEnds, _relationshipEnds)&&const DeepCollectionEquality().equals(other._cohabitingChanges, _cohabitingChanges)&&const DeepCollectionEquality().equals(other._castDeaths, _castDeaths)&&(identical(other.relationshipTargetId, relationshipTargetId) || other.relationshipTargetId == relationshipTargetId)&&(identical(other.relationshipChange, relationshipChange) || other.relationshipChange == relationshipChange)&&(identical(other.unlockEventId, unlockEventId) || other.unlockEventId == unlockEventId)&&(identical(other.causesDeath, causesDeath) || other.causesDeath == causesDeath)&&const DeepCollectionEquality().equals(other._moralImpactTemplates, _moralImpactTemplates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_skillChanges),const DeepCollectionEquality().hash(_hiddenMetricChanges),healthChange,moneyChange,const DeepCollectionEquality().hash(_traitChance),const DeepCollectionEquality().hash(_newPeople),const DeepCollectionEquality().hash(_relationshipChanges),const DeepCollectionEquality().hash(_relationshipTypeChanges),const DeepCollectionEquality().hash(_relationshipEnds),const DeepCollectionEquality().hash(_cohabitingChanges),const DeepCollectionEquality().hash(_castDeaths),relationshipTargetId,relationshipChange,unlockEventId,causesDeath,const DeepCollectionEquality().hash(_moralImpactTemplates));

@override
String toString() {
  return 'EventConsequences(skillChanges: $skillChanges, hiddenMetricChanges: $hiddenMetricChanges, healthChange: $healthChange, moneyChange: $moneyChange, traitChance: $traitChance, newPeople: $newPeople, relationshipChanges: $relationshipChanges, relationshipTypeChanges: $relationshipTypeChanges, relationshipEnds: $relationshipEnds, cohabitingChanges: $cohabitingChanges, castDeaths: $castDeaths, relationshipTargetId: $relationshipTargetId, relationshipChange: $relationshipChange, unlockEventId: $unlockEventId, causesDeath: $causesDeath, moralImpactTemplates: $moralImpactTemplates)';
}


}

/// @nodoc
abstract mixin class _$EventConsequencesCopyWith<$Res> implements $EventConsequencesCopyWith<$Res> {
  factory _$EventConsequencesCopyWith(_EventConsequences value, $Res Function(_EventConsequences) _then) = __$EventConsequencesCopyWithImpl;
@override @useResult
$Res call({
 Map<SkillType, int> skillChanges, Map<HiddenMetricType, double> hiddenMetricChanges, int healthChange, int moneyChange, Map<TraitType, double> traitChance, Map<String, EventNewPerson> newPeople, Map<String, int> relationshipChanges, Map<String, String> relationshipTypeChanges, List<String> relationshipEnds, Map<String, bool> cohabitingChanges, List<String> castDeaths, String? relationshipTargetId, int relationshipChange, String? unlockEventId, bool causesDeath, List<MoralImpactTemplate> moralImpactTemplates
});




}
/// @nodoc
class __$EventConsequencesCopyWithImpl<$Res>
    implements _$EventConsequencesCopyWith<$Res> {
  __$EventConsequencesCopyWithImpl(this._self, this._then);

  final _EventConsequences _self;
  final $Res Function(_EventConsequences) _then;

/// Create a copy of EventConsequences
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? skillChanges = null,Object? hiddenMetricChanges = null,Object? healthChange = null,Object? moneyChange = null,Object? traitChance = null,Object? newPeople = null,Object? relationshipChanges = null,Object? relationshipTypeChanges = null,Object? relationshipEnds = null,Object? cohabitingChanges = null,Object? castDeaths = null,Object? relationshipTargetId = freezed,Object? relationshipChange = null,Object? unlockEventId = freezed,Object? causesDeath = null,Object? moralImpactTemplates = null,}) {
  return _then(_EventConsequences(
skillChanges: null == skillChanges ? _self._skillChanges : skillChanges // ignore: cast_nullable_to_non_nullable
as Map<SkillType, int>,hiddenMetricChanges: null == hiddenMetricChanges ? _self._hiddenMetricChanges : hiddenMetricChanges // ignore: cast_nullable_to_non_nullable
as Map<HiddenMetricType, double>,healthChange: null == healthChange ? _self.healthChange : healthChange // ignore: cast_nullable_to_non_nullable
as int,moneyChange: null == moneyChange ? _self.moneyChange : moneyChange // ignore: cast_nullable_to_non_nullable
as int,traitChance: null == traitChance ? _self._traitChance : traitChance // ignore: cast_nullable_to_non_nullable
as Map<TraitType, double>,newPeople: null == newPeople ? _self._newPeople : newPeople // ignore: cast_nullable_to_non_nullable
as Map<String, EventNewPerson>,relationshipChanges: null == relationshipChanges ? _self._relationshipChanges : relationshipChanges // ignore: cast_nullable_to_non_nullable
as Map<String, int>,relationshipTypeChanges: null == relationshipTypeChanges ? _self._relationshipTypeChanges : relationshipTypeChanges // ignore: cast_nullable_to_non_nullable
as Map<String, String>,relationshipEnds: null == relationshipEnds ? _self._relationshipEnds : relationshipEnds // ignore: cast_nullable_to_non_nullable
as List<String>,cohabitingChanges: null == cohabitingChanges ? _self._cohabitingChanges : cohabitingChanges // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,castDeaths: null == castDeaths ? _self._castDeaths : castDeaths // ignore: cast_nullable_to_non_nullable
as List<String>,relationshipTargetId: freezed == relationshipTargetId ? _self.relationshipTargetId : relationshipTargetId // ignore: cast_nullable_to_non_nullable
as String?,relationshipChange: null == relationshipChange ? _self.relationshipChange : relationshipChange // ignore: cast_nullable_to_non_nullable
as int,unlockEventId: freezed == unlockEventId ? _self.unlockEventId : unlockEventId // ignore: cast_nullable_to_non_nullable
as String?,causesDeath: null == causesDeath ? _self.causesDeath : causesDeath // ignore: cast_nullable_to_non_nullable
as bool,moralImpactTemplates: null == moralImpactTemplates ? _self._moralImpactTemplates : moralImpactTemplates // ignore: cast_nullable_to_non_nullable
as List<MoralImpactTemplate>,
  ));
}


}

// dart format on
