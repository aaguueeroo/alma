// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_unlock.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StoreUnlock _$StoreUnlockFromJson(Map<String, dynamic> json) => _StoreUnlock(
  lifeStage:
      $enumDecodeNullable(_$LifeStageEnumMap, json['lifeStage']) ??
      LifeStage.child,
);

Map<String, dynamic> _$StoreUnlockToJson(_StoreUnlock instance) =>
    <String, dynamic>{'lifeStage': _$LifeStageEnumMap[instance.lifeStage]!};

const _$LifeStageEnumMap = {
  LifeStage.child: 'child',
  LifeStage.teenager: 'teenager',
  LifeStage.adult: 'adult',
  LifeStage.senior: 'senior',
};
