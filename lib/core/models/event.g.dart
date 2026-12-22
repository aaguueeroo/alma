// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GameEvent _$GameEventFromJson(Map<String, dynamic> json) => _GameEvent(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  triggerConditions: EventTriggerConditions.fromJson(
    json['triggerConditions'] as Map<String, dynamic>,
  ),
  choices: (json['choices'] as List<dynamic>)
      .map((e) => EventOption.fromJson(e as Map<String, dynamic>))
      .toList(),
  cast:
      (json['cast'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry(k, EventCastSlot.fromJson(e as Map<String, dynamic>)),
      ) ??
      const {},
  castNpcIds:
      (json['castNpcIds'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const {},
);

Map<String, dynamic> _$GameEventToJson(_GameEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'triggerConditions': instance.triggerConditions,
      'choices': instance.choices,
      'cast': instance.cast,
      'castNpcIds': instance.castNpcIds,
    };

_EventTriggerConditions _$EventTriggerConditionsFromJson(
  Map<String, dynamic> json,
) => _EventTriggerConditions(
  minAge: (json['minAge'] as num?)?.toInt() ?? 0,
  maxAge: (json['maxAge'] as num?)?.toInt() ?? 100,
  requiredTraits:
      (json['requiredTraits'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$TraitTypeEnumMap, e))
          .toList() ??
      const [],
  forbiddenTraits:
      (json['forbiddenTraits'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$TraitTypeEnumMap, e))
          .toList() ??
      const [],
  minHealth: (json['minHealth'] as num?)?.toInt() ?? 0,
  baseChance: (json['baseChance'] as num?)?.toDouble() ?? 1.0,
  requiredSection: $enumDecodeNullable(
    _$SectionTypeEnumMap,
    json['requiredSection'],
  ),
  minSectionPerformance: (json['minSectionPerformance'] as num?)?.toInt(),
  triggerPhase: $enumDecodeNullable(
    _$EventTriggerPhaseEnumMap,
    json['triggerPhase'],
  ),
  triggerAfterActionIds: (json['triggerAfterActionIds'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  requiresEmployment: json['requiresEmployment'] as bool? ?? false,
  requiredJobIds: (json['requiredJobIds'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  requiresEnrollment: json['requiresEnrollment'] as bool? ?? false,
  requiredProgramIds: (json['requiredProgramIds'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  requiredUnlockEventId: json['requiredUnlockEventId'] as String?,
  minYearsAfterUnlock: (json['minYearsAfterUnlock'] as num?)?.toInt() ?? 1,
  forbiddenRelationshipTypeIds:
      (json['forbiddenRelationshipTypeIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
);

Map<String, dynamic> _$EventTriggerConditionsToJson(
  _EventTriggerConditions instance,
) => <String, dynamic>{
  'minAge': instance.minAge,
  'maxAge': instance.maxAge,
  'requiredTraits': instance.requiredTraits
      .map((e) => _$TraitTypeEnumMap[e]!)
      .toList(),
  'forbiddenTraits': instance.forbiddenTraits
      .map((e) => _$TraitTypeEnumMap[e]!)
      .toList(),
  'minHealth': instance.minHealth,
  'baseChance': instance.baseChance,
  'requiredSection': _$SectionTypeEnumMap[instance.requiredSection],
  'minSectionPerformance': instance.minSectionPerformance,
  'triggerPhase': _$EventTriggerPhaseEnumMap[instance.triggerPhase],
  'triggerAfterActionIds': instance.triggerAfterActionIds,
  'requiresEmployment': instance.requiresEmployment,
  'requiredJobIds': instance.requiredJobIds,
  'requiresEnrollment': instance.requiresEnrollment,
  'requiredProgramIds': instance.requiredProgramIds,
  'requiredUnlockEventId': instance.requiredUnlockEventId,
  'minYearsAfterUnlock': instance.minYearsAfterUnlock,
  'forbiddenRelationshipTypeIds': instance.forbiddenRelationshipTypeIds,
};

const _$TraitTypeEnumMap = {
  TraitType.impulsive: 'impulsive',
  TraitType.calm: 'calm',
  TraitType.generous: 'generous',
  TraitType.ambitious: 'ambitious',
  TraitType.loyal: 'loyal',
  TraitType.selfish: 'selfish',
  TraitType.brave: 'brave',
  TraitType.shy: 'shy',
  TraitType.creative: 'creative',
  TraitType.stubborn: 'stubborn',
  TraitType.kind: 'kind',
  TraitType.pessimistic: 'pessimistic',
  TraitType.optimistic: 'optimistic',
  TraitType.curious: 'curious',
  TraitType.lazy: 'lazy',
};

const _$SectionTypeEnumMap = {
  SectionType.education: 'education',
  SectionType.work: 'work',
  SectionType.health: 'health',
  SectionType.social: 'social',
};

const _$EventTriggerPhaseEnumMap = {
  EventTriggerPhase.afterAction: 'afterAction',
  EventTriggerPhase.yearEnd: 'yearEnd',
};
