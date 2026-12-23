// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_new_person.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EventNewPerson _$EventNewPersonFromJson(Map<String, dynamic> json) =>
    _EventNewPerson(
      relationshipTypeId: json['relationshipTypeId'] as String,
      age: (json['age'] as num?)?.toInt(),
    );

Map<String, dynamic> _$EventNewPersonToJson(_EventNewPerson instance) =>
    <String, dynamic>{
      'relationshipTypeId': instance.relationshipTypeId,
      'age': instance.age,
    };
