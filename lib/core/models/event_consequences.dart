import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:alma/core/models/enums/skill_type.dart';
import 'package:alma/core/models/enums/trait_type.dart';
import 'package:alma/core/models/enums/hidden_metric_type.dart';
import 'package:alma/core/models/event_new_person.dart';
import 'package:alma/core/models/moral_impact.dart';

part 'event_consequences.freezed.dart';
part 'event_consequences.g.dart';

@freezed
sealed class EventConsequences with _$EventConsequences {
  const factory EventConsequences({
    @Default({}) Map<SkillType, int> skillChanges,
    @Default({}) Map<HiddenMetricType, double> hiddenMetricChanges,
    @Default(0) int healthChange,
    @Default(0) int moneyChange,
    @Default({}) Map<TraitType, double> traitChance,

    /// Slot name to someone who enters the life with this outcome. The rest of
    /// the outcome can name that slot like the ones of the event's cast.
    @Default({}) Map<String, EventNewPerson> newPeople,

    /// Cast slot name to the change in that relationship's value.
    @Default({}) Map<String, int> relationshipChanges,

    /// Cast slot name to the type that relationship becomes.
    @Default({}) Map<String, String> relationshipTypeChanges,

    /// Cast slot names of the people who leave the player's life.
    @Default([]) List<String> relationshipEnds,

    /// Cast slot name to whether that person lives with the player from now on.
    @Default({}) Map<String, bool> cohabitingChanges,

    /// Cast slot names of the people who die.
    @Default([]) List<String> castDeaths,

    /// Changes one relationship by NPC id. Events written for the current
    /// format use [relationshipChanges] instead.
    String? relationshipTargetId,
    @Default(0) int relationshipChange,
    String? unlockEventId,
    @Default(false) bool causesDeath,
    @Default([]) List<MoralImpactTemplate> moralImpactTemplates,
  }) = _EventConsequences;

  factory EventConsequences.fromJson(Map<String, dynamic> json) =>
      _$EventConsequencesFromJson(json);
}
