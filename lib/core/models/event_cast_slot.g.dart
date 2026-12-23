// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_cast_slot.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EventCastSlot _$EventCastSlotFromJson(Map<String, dynamic> json) =>
    _EventCastSlot(
      relationshipTypeIds:
          (json['relationshipTypeIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      minValue: (json['minValue'] as num?)?.toInt(),
      maxValue: (json['maxValue'] as num?)?.toInt(),
      minAge: (json['minAge'] as num?)?.toInt(),
      maxAge: (json['maxAge'] as num?)?.toInt(),
      cohabiting: json['cohabiting'] as bool?,
      createIfMissing: json['createIfMissing'] as bool? ?? false,
    );

Map<String, dynamic> _$EventCastSlotToJson(_EventCastSlot instance) =>
    <String, dynamic>{
      'relationshipTypeIds': instance.relationshipTypeIds,
      'minValue': instance.minValue,
      'maxValue': instance.maxValue,
      'minAge': instance.minAge,
      'maxAge': instance.maxAge,
      'cohabiting': instance.cohabiting,
      'createIfMissing': instance.createIfMissing,
    };
