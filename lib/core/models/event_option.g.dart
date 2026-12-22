// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_option.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EventOption _$EventOptionFromJson(Map<String, dynamic> json) => _EventOption(
  description: json['description'] as String,
  outcomes: (json['outcomes'] as List<dynamic>)
      .map((e) => EventOutcome.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$EventOptionToJson(_EventOption instance) =>
    <String, dynamic>{
      'description': instance.description,
      'outcomes': instance.outcomes,
    };
