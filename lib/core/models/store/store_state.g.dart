// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StoreState _$StoreStateFromJson(Map<String, dynamic> json) => _StoreState(
  home: json['home'] == null
      ? null
      : OwnedStoreItem.fromJson(json['home'] as Map<String, dynamic>),
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => OwnedStoreItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$StoreStateToJson(_StoreState instance) =>
    <String, dynamic>{
      'home': instance.home?.toJson(),
      'items': instance.items.map((e) => e.toJson()).toList(),
    };
