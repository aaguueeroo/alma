// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StoreItem _$StoreItemFromJson(Map<String, dynamic> json) => _StoreItem(
  id: json['id'] as String,
  name: json['name'] as String,
  nameWithArticle: json['nameWithArticle'] as String,
  description: json['description'] as String,
  shelf: $enumDecode(_$StoreShelfEnumMap, json['shelf']),
  kind: $enumDecode(_$StoreItemKindEnumMap, json['kind']),
  unlock: json['unlock'] == null
      ? const StoreUnlock()
      : StoreUnlock.fromJson(json['unlock'] as Map<String, dynamic>),
  price: (json['price'] as num?)?.toInt() ?? 0,
  yearlyCost: (json['yearlyCost'] as num?)?.toInt() ?? 0,
  lastsYears: (json['lastsYears'] as num?)?.toInt(),
  spaces: (json['spaces'] as num?)?.toInt() ?? 0,
  homeKinds:
      (json['homeKinds'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  spacesNeeded: (json['spacesNeeded'] as num?)?.toInt() ?? 0,
  requiredHomeKind: json['requiredHomeKind'] as String?,
  effects:
      (json['effects'] as List<dynamic>?)
          ?.map((e) => StoreEffect.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$StoreItemToJson(_StoreItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'nameWithArticle': instance.nameWithArticle,
      'description': instance.description,
      'shelf': _$StoreShelfEnumMap[instance.shelf]!,
      'kind': _$StoreItemKindEnumMap[instance.kind]!,
      'unlock': instance.unlock,
      'price': instance.price,
      'yearlyCost': instance.yearlyCost,
      'lastsYears': instance.lastsYears,
      'spaces': instance.spaces,
      'homeKinds': instance.homeKinds,
      'spacesNeeded': instance.spacesNeeded,
      'requiredHomeKind': instance.requiredHomeKind,
      'effects': instance.effects,
    };

const _$StoreShelfEnumMap = {
  StoreShelf.home: 'home',
  StoreShelf.work: 'work',
  StoreShelf.study: 'study',
  StoreShelf.health: 'health',
};

const _$StoreItemKindEnumMap = {
  StoreItemKind.rentedHome: 'rentedHome',
  StoreItemKind.ownedHome: 'ownedHome',
  StoreItemKind.object: 'object',
  StoreItemKind.membership: 'membership',
};
