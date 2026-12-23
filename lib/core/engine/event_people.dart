import 'dart:math';

import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/core/engine/npc_factory.dart';
import 'package:alma/core/engine/seeded_random.dart';
import 'package:alma/core/engine/social_engine.dart';
import 'package:alma/core/models/enums/event_appearance_requirement.dart';
import 'package:alma/core/models/enums/pronoun.dart';
import 'package:alma/core/models/event_cast_member.dart';
import 'package:alma/core/models/event_cast_slot.dart';
import 'package:alma/core/models/event_new_person.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/social/life_relationships.dart';
import 'package:alma/core/models/social/relationship.dart';
import 'package:alma/core/models/social/relationship_event_appearance.dart';

/// What events need from the social engine: bringing people into a life and
/// saying who they are.
class EventPeople {
  const EventPeople({required this.socialEngine});

  final SocialEngine socialEngine;

  /// Whether an event may bring someone new for [slot], who would fit in it.
  /// [alreadyComing] are the types of the people it brings for its other slots.
  bool canAppear(
    EventCastSlot slot,
    LifeState state, {
    Iterable<String> alreadyComing = const [],
  }) {
    final String? typeId = slot.relationshipTypeIds.firstOrNull;
    if (!slot.createIfMissing || typeId == null) return false;
    final RelationshipEventAppearance? appearance = socialEngine
        .getSubtype(typeId)
        ?.eventAppearance;
    if (appearance == null) return false;
    final bool meetsRequirement = switch (appearance.requires) {
      EventAppearanceRequirement.enrollment =>
        state.educationState?.currentEnrollment?.isActive ?? false,
      EventAppearanceRequirement.employment =>
        state.workState?.currentEmployments.isNotEmpty ?? false,
      null => true,
    };
    if (!meetsRequirement ||
        !slot.acceptsValue(kDefaultRelationshipValue) ||
        !slot.acceptsCohabiting(false) ||
        _agesFor(slot, state) == null) {
      return false;
    }
    final int? limit = appearance.maxInLife;
    if (limit == null) return true;
    final int count =
        state.knownRelationships
            .where((Relationship r) => r.displayTypeId == typeId)
            .length +
        alreadyComing.where((String id) => id == typeId).length;
    return count < limit;
  }

  /// Someone new for a slot nobody fits. Only for a slot that [canAppear].
  /// [jobIds] are the jobs the event is about, if any.
  (LifeState, Relationship) bringForSlot(
    EventCastSlot slot,
    LifeState state,
    SeededRandom rng, {
    Iterable<String> jobIds = const [],
  }) {
    final AgeRange ages = _agesFor(slot, state)!;
    return socialEngine.meetPerson(
      state,
      slot.relationshipTypeIds.first,
      rng,
      age: ages.min + rng.nextInt(ages.max - ages.min + 1),
      jobIds: jobIds,
    );
  }

  /// The ages that suit both what the person is to the player and the slot.
  AgeRange? _agesFor(EventCastSlot slot, LifeState state) {
    final String typeId = slot.relationshipTypeIds.first;
    final AgeRange typical = NpcFactory.ageRange(typeId, state.age);
    final int youngest = max(typical.min, slot.minAge ?? 0);
    final int oldest = min(typical.max, slot.maxAge ?? typical.max);
    return youngest > oldest ? null : (min: youngest, max: oldest);
  }

  /// Someone new who comes with an outcome. The outcome's own log line tells
  /// how they came, so there is no other. [jobIds] are the jobs the event is
  /// about, if any.
  (LifeState, Relationship) bringForOutcome(
    EventNewPerson person,
    LifeState state,
    SeededRandom rng, {
    Iterable<String> jobIds = const [],
  }) => socialEngine.meetPerson(
    state,
    person.relationshipTypeId,
    rng,
    age: person.age,
    announce: false,
    jobIds: jobIds,
  );

  EventCastMember describe(Relationship person) {
    final Pronoun pronoun = person.npc.effectivePronoun;
    return EventCastMember(
      name: person.npc.firstName,
      role: socialEngine.roleOf(person),
      pronounSubject: pronoun.subjectForm,
      pronounObject: pronoun.objectForm,
      pronounPossessive: pronoun.possessiveForm,
    );
  }
}
