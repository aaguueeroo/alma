import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:alma/core/models/event_cast_slot.dart';
import 'package:alma/core/models/event_option.dart';
import 'package:alma/core/models/enums/section_type.dart';
import 'package:alma/core/models/enums/trait_type.dart';

part 'event.freezed.dart';
part 'event.g.dart';

enum EventTriggerPhase { afterAction, yearEnd }

@freezed
sealed class GameEvent with _$GameEvent {
  const factory GameEvent({
    required String id,
    required String title,
    required String description,
    required EventTriggerConditions triggerConditions,
    required List<EventOption> choices,

    /// The people the event needs, by slot name.
    @Default({}) Map<String, EventCastSlot> cast,

    /// Slot name to NPC id. Empty in the content files: filled in when the
    /// event happens in a life, together with the names in its texts.
    @Default({}) Map<String, String> castNpcIds,
  }) = _GameEvent;

  factory GameEvent.fromJson(Map<String, dynamic> json) =>
      _$GameEventFromJson(json);
}

@freezed
sealed class EventTriggerConditions with _$EventTriggerConditions {
  const factory EventTriggerConditions({
    @Default(0) int minAge,
    @Default(100) int maxAge,
    @Default([]) List<TraitType> requiredTraits,
    @Default([]) List<TraitType> forbiddenTraits,
    @Default(0) int minHealth,
    @Default(1.0) double baseChance,
    SectionType? requiredSection,
    int? minSectionPerformance,
    EventTriggerPhase? triggerPhase,
    List<String>? triggerAfterActionIds,
    @Default(false) bool requiresEmployment,
    List<String>? requiredJobIds,
    @Default(false) bool requiresEnrollment,
    List<String>? requiredProgramIds,
    String? requiredUnlockEventId,
    @Default(1) int minYearsAfterUnlock,

    /// The player has nobody of these types who is alive and still in their
    /// life.
    @Default([]) List<String> forbiddenRelationshipTypeIds,
  }) = _EventTriggerConditions;

  factory EventTriggerConditions.fromJson(Map<String, dynamic> json) =>
      _$EventTriggerConditionsFromJson(json);
}
