// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_effect.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StoreEffect _$StoreEffectFromJson(Map<String, dynamic> json) => _StoreEffect(
  type: $enumDecode(_$StoreEffectTypeEnumMap, json['type']),
  value: (json['value'] as num).toDouble(),
  untilAge: (json['untilAge'] as num?)?.toInt(),
  exclusiveGroup: json['exclusiveGroup'] as String?,
);

Map<String, dynamic> _$StoreEffectToJson(_StoreEffect instance) =>
    <String, dynamic>{
      'type': _$StoreEffectTypeEnumMap[instance.type]!,
      'value': instance.value,
      'untilAge': instance.untilAge,
      'exclusiveGroup': instance.exclusiveGroup,
    };

const _$StoreEffectTypeEnumMap = {
  StoreEffectType.workPerformance: 'workPerformance',
  StoreEffectType.studyPerformance: 'studyPerformance',
  StoreEffectType.freeDays: 'freeDays',
  StoreEffectType.physical: 'physical',
  StoreEffectType.mental: 'mental',
  StoreEffectType.stress: 'stress',
  StoreEffectType.slowerDecline: 'slowerDecline',
};
