// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StoreSettings _$StoreSettingsFromJson(Map<String, dynamic> json) =>
    _StoreSettings(
      lifeStages: (json['lifeStages'] as Map<String, dynamic>).map(
        (k, e) =>
            MapEntry($enumDecode(_$LifeStageEnumMap, k), (e as num).toInt()),
      ),
      effectCaps:
          (json['effectCaps'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              $enumDecode(_$StoreEffectTypeEnumMap, k),
              (e as num).toDouble(),
            ),
          ) ??
          const {},
      homeKinds:
          (json['homeKinds'] as List<dynamic>?)
              ?.map((e) => StoreHomeKind.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      objectResaleShare: (json['objectResaleShare'] as num?)?.toDouble() ?? 0.5,
      homeSellingCostShare:
          (json['homeSellingCostShare'] as num?)?.toDouble() ?? 0.05,
    );

Map<String, dynamic> _$StoreSettingsToJson(_StoreSettings instance) =>
    <String, dynamic>{
      'lifeStages': instance.lifeStages.map(
        (k, e) => MapEntry(_$LifeStageEnumMap[k]!, e),
      ),
      'effectCaps': instance.effectCaps.map(
        (k, e) => MapEntry(_$StoreEffectTypeEnumMap[k]!, e),
      ),
      'homeKinds': instance.homeKinds,
      'objectResaleShare': instance.objectResaleShare,
      'homeSellingCostShare': instance.homeSellingCostShare,
    };

const _$LifeStageEnumMap = {
  LifeStage.child: 'child',
  LifeStage.teenager: 'teenager',
  LifeStage.adult: 'adult',
  LifeStage.senior: 'senior',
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
