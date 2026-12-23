// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_outcome.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EventOutcome _$EventOutcomeFromJson(Map<String, dynamic> json) =>
    _EventOutcome(
      weight: (json['weight'] as num?)?.toDouble() ?? 1.0,
      resultDialogText: json['resultDialogText'] as String?,
      logMessage: json['logMessage'] as String?,
      consequences: json['consequences'] == null
          ? const EventConsequences()
          : EventConsequences.fromJson(
              json['consequences'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$EventOutcomeToJson(_EventOutcome instance) =>
    <String, dynamic>{
      'weight': instance.weight,
      'resultDialogText': instance.resultDialogText,
      'logMessage': instance.logMessage,
      'consequences': instance.consequences,
    };
