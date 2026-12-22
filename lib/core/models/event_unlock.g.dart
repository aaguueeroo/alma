// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_unlock.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EventUnlock _$EventUnlockFromJson(Map<String, dynamic> json) => _EventUnlock(
  year: (json['year'] as num).toInt(),
  castNpcIds:
      (json['castNpcIds'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const {},
  hasHappened: json['hasHappened'] as bool? ?? false,
);

Map<String, dynamic> _$EventUnlockToJson(_EventUnlock instance) =>
    <String, dynamic>{
      'year': instance.year,
      'castNpcIds': instance.castNpcIds,
      'hasHappened': instance.hasHappened,
    };
