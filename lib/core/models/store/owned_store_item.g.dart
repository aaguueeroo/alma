// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'owned_store_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OwnedStoreItem _$OwnedStoreItemFromJson(Map<String, dynamic> json) =>
    _OwnedStoreItem(
      itemId: json['itemId'] as String,
      pricePaid: (json['pricePaid'] as num?)?.toInt() ?? 0,
      boughtYear: (json['boughtYear'] as num).toInt(),
    );

Map<String, dynamic> _$OwnedStoreItemToJson(_OwnedStoreItem instance) =>
    <String, dynamic>{
      'itemId': instance.itemId,
      'pricePaid': instance.pricePaid,
      'boughtYear': instance.boughtYear,
    };
