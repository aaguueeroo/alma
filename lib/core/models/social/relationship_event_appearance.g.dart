// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'relationship_event_appearance.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RelationshipEventAppearance _$RelationshipEventAppearanceFromJson(
  Map<String, dynamic> json,
) => _RelationshipEventAppearance(
  maxInLife: (json['maxInLife'] as num?)?.toInt(),
  requires: $enumDecodeNullable(
    _$EventAppearanceRequirementEnumMap,
    json['requires'],
  ),
);

Map<String, dynamic> _$RelationshipEventAppearanceToJson(
  _RelationshipEventAppearance instance,
) => <String, dynamic>{
  'maxInLife': instance.maxInLife,
  'requires': _$EventAppearanceRequirementEnumMap[instance.requires],
};

const _$EventAppearanceRequirementEnumMap = {
  EventAppearanceRequirement.enrollment: 'enrollment',
  EventAppearanceRequirement.employment: 'employment',
};
